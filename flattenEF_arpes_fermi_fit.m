function [Sflat,ridgeRaw,shiftFit,info] = flattenEF_arpes_fermi_fit(S,varargin)
% Circular ROI -> per-x sparse FD fits along y -> 2D spike removal
% -> independent y-polynomial -> final smoothing -> flatten inside ROI only.
p=inputParser;
addParameter(p,'EnergyWindow',[]); addParameter(p,'YFitPoints',6); addParameter(p,'RegionSize',[1 7]);
addParameter(p,'SmoothPts',5); addParameter(p,'RemoveSpikes',true); addParameter(p,'SpikeThreshold',0.010);
addParameter(p,'YFitOrder',2); addParameter(p,'FinalSmooth',[3 1]);
addParameter(p,'Temperature0',20); addParameter(p,'Resolution0',0.015);
addParameter(p,'TemperatureBounds',[1 500]); addParameter(p,'ResolutionBounds',[0.001 0.1]);
addParameter(p,'CenterK',[0 0]); addParameter(p,'Radius',Inf); addParameter(p,'Sign',1);
addParameter(p,'InterpMethod','linear'); addParameter(p,'ExtrapValue',NaN); addParameter(p,'DoPlot',true);
parse(p,varargin{:});
EW=p.Results.EnergyWindow; YFitPoints=round(p.Results.YFitPoints); RegionSize=round(p.Results.RegionSize(:).');
SmoothPts=round(p.Results.SmoothPts); RemoveSpikes=logical(p.Results.RemoveSpikes); SpikeThreshold=p.Results.SpikeThreshold;
YFitOrder=round(p.Results.YFitOrder); FinalSmooth=round(p.Results.FinalSmooth(:).');
Temperature0=p.Results.Temperature0; Resolution0=p.Results.Resolution0;
TemperatureBounds=sort(p.Results.TemperatureBounds); ResolutionBounds=sort(p.Results.ResolutionBounds);
CenterK=p.Results.CenterK(:).'; Radius=p.Results.Radius; sgn=p.Results.Sign;
interpMethod=char(p.Results.InterpMethod); extrapValue=p.Results.ExtrapValue; doPlot=p.Results.DoPlot;
if YFitPoints<2,error('YFitPoints must be >= 2.');end
if numel(RegionSize)~=2||any(RegionSize<1),error('RegionSize must be [Nx Ny].');end
if SpikeThreshold<0,error('SpikeThreshold must be >= 0.');end
if numel(FinalSmooth)~=2||any(FinalSmooth<1),error('FinalSmooth must be [Nx Ny].');end
if YFitOrder<0||YFitPoints<YFitOrder+1,error('Need YFitPoints >= YFitOrder+1.');end
if numel(CenterK)~=2,error('CenterK must be [kx ky].');end
if ~(isscalar(Radius)&&Radius>0),error('Radius must be positive.');end

x=S.x(:); y=S.y(:); z=S.z(:); V=S.value; nx=numel(x); ny=numel(y); nz=numel(z);
if isequal(size(V),[nx ny nz]),Vuse=V;backperm=false;
elseif isequal(size(V),[ny nx nz]),Vuse=permute(V,[2 1 3]);backperm=true;
else,error('S.value must be [nx,ny,nz] or [ny,nx,nz].');end
if isempty(EW)
    if min(z)<=0&&max(z)>=0,EW=[max(min(z),-0.15),min(max(z),0.06)];
    else,z0=median(z);dz0=0.1*(max(z)-min(z));EW=[z0-dz0,z0+dz0];end
end
EW=sort(EW); idxWin=find(z>=EW(1)&z<=EW(2));
if numel(idxWin)<10,error('EnergyWindow contains too few energy points.');end
Efit=z(idxWin); EfitRow=Efit(:).';

% Circular ROI on the full k grid.
[Xfull,Yfull]=ndgrid(x,y);
roiMask=(Xfull-CenterK(1)).^2+(Yfull-CenterK(2)).^2<=Radius^2;
activeX=find(any(roiMask,2));
if isempty(activeX),error('The selected circle contains no data points.');end

% Each active x gets its own y fitting positions inside the circular cross-section.
iyCentersMap=nan(nx,YFitPoints); ySampleMap=nan(nx,YFitPoints);
for ix=activeX(:).'
    insideY=find(roiMask(ix,:));
    if numel(insideY)<YFitOrder+1,continue;end
    iyMin=insideY(1); iyMax=insideY(end);
    div=linspace(iyMin,iyMax,YFitPoints+4);
    ids=unique(round(div(3:end-2)),'stable');
    if numel(ids)~=YFitPoints,continue;end
    iyCentersMap(ix,:)=ids;
    ySampleMap(ix,:)=y(ids);
end
activeX=find(all(isfinite(iyCentersMap),2));
if isempty(activeX),error('Circle is too small for the requested YFitPoints/YFitOrder.');end
fprintf('\nCircular ROI: center=(%.6g, %.6g), radius=%.6g\n',CenterK(1),CenterK(2),Radius);
fprintf('Active x rows: %d/%d; FD fits: %d x %d = %d\n',numel(activeX),nx,numel(activeX),YFitPoints,numel(activeX)*YFitPoints);

rxL=floor((RegionSize(1)-1)/2);rxR=RegionSize(1)-1-rxL;ryL=floor((RegionSize(2)-1)/2);ryR=RegionSize(2)-1-ryL;
ridgeRaw=nan(nx,YFitPoints); fitTemperature=ridgeRaw; fitResolution=ridgeRaw; fitA0=ridgeRaw; fitE0=ridgeRaw;
fitV0=ridgeRaw; fitBackground=ridgeRaw; fitRMSE=ridgeRaw;
fitEDC=nan(nx,YFitPoints,numel(Efit)); fitModel=fitEDC;

for ix=activeX(:).'
    for ib=1:YFitPoints
        iy=iyCentersMap(ix,ib);
        % Average only pixels that are inside the circle.
        ix1=max(1,ix-rxL);ix2=min(nx,ix+rxR);iy1=max(1,iy-ryL);iy2=min(ny,iy+ryR);
        block=Vuse(ix1:ix2,iy1:iy2,idxWin);
        localMask=roiMask(ix1:ix2,iy1:iy2);
        block=reshape(block,[],numel(Efit)); keep=localMask(:);
        block=block(keep,:); mask=isfinite(block); block(~mask)=0;
        den=sum(mask,1);den(den==0)=NaN;spec=sum(block,1)./den;spec=spec(:).';good=isfinite(spec);
        if nnz(good)<10,continue;end
        if any(~good),spec=interp1(EfitRow(good),spec(good),EfitRow,'linear','extrap');end
        if SmoothPts>1
            try,specS=smoothdata(spec,'gaussian',SmoothPts);catch,specS=movmean(spec,SmoothPts);end
        else,specS=spec;end
        fitEDC(ix,ib,:)=reshape(specS,1,1,[]);
        dIdE=gradient(specS,EfitRow);[~,ie]=min(dIdE);Ef0=EfitRow(ie);
        nOcc=max(3,round(0.30*numel(EfitRow)));pl=polyfit(EfitRow(1:nOcc),specS(1:nOcc),1);
        a00=-pl(1);E00=Ef0;V00=polyval(pl,E00);nHigh=max(2,round(0.15*numel(EfitRow)));bk0=mean(specS(end-nHigh+1:end));
        coef0=[Ef0 Temperature0 Resolution0 a00 E00 V00 bk0];ir=max(specS)-min(specS);if ir<=0,ir=max(abs(mean(specS)),1);end
        ss=ir/max(EW(2)-EW(1),eps);
        LB=[EW(1) TemperatureBounds(1) ResolutionBounds(1) -20*ss EW(1) min(specS)-5*ir min(specS)-5*ir];
        UB=[EW(2) TemperatureBounds(2) ResolutionBounds(2) 20*ss EW(2) max(specS)+5*ir max(specS)+5*ir];
        coef0=max(coef0,LB+1e-10.*max(abs(LB),1));coef0=min(coef0,UB-1e-10.*max(abs(UB),1));
        try
            opts=optimoptions('lsqcurvefit','Display','off','MaxIterations',500,'MaxFunctionEvaluations',5000);
            cf=lsqcurvefit(@(coef,xData)fdDistribution(xData,coef),coef0,EfitRow,specS,LB,UB,opts);
        catch ME
            fprintf('Warning: FD fit failed at x=%d, yfit=%d: %s\n',ix,ib,ME.message);continue
        end
        mdl=fdDistribution(EfitRow,cf);ridgeRaw(ix,ib)=cf(1);fitTemperature(ix,ib)=cf(2);fitResolution(ix,ib)=cf(3);
        fitA0(ix,ib)=cf(4);fitE0(ix,ib)=cf(5);fitV0(ix,ib)=cf(6);fitBackground(ix,ib)=cf(7);
        fitRMSE(ix,ib)=sqrt(mean((mdl-specS).^2));fitModel(ix,ib,:)=reshape(mdl,1,1,[]);
    end
end

% 2D spike removal on the sparse (x, fit-slot) ridge. Detection and replacement use neighbor mean.
ridgeClean=ridgeRaw;spikeMask=false(size(ridgeRaw));
if RemoveSpikes
    for ix=activeX(:).'
        for ib=1:YFitPoints
            if ~isfinite(ridgeRaw(ix,ib)),continue;end
            ix1=max(1,ix-1);ix2=min(nx,ix+1);ib1=max(1,ib-1);ib2=min(YFitPoints,ib+1);
            nb=ridgeRaw(ix1:ix2,ib1:ib2);cx=ix-ix1+1;cy=ib-ib1+1;nb(cx,cy)=NaN;
            neighbors=nb(isfinite(nb));if isempty(neighbors),continue;end
            neighborMean=mean(neighbors);
            if abs(ridgeRaw(ix,ib)-neighborMean)>SpikeThreshold
                spikeMask(ix,ib)=true;ridgeClean(ix,ib)=neighborMean;
            end
        end
    end
end
fprintf('2D spike removal: %d points replaced\n',nnz(spikeMask));

% Independent y polynomial for every active x.
% The circle is ONLY a fitting mask. Once pY is obtained from circle-inside
% FD points, evaluate that polynomial over the FULL y axis (extrapolation).
EFsurfaceRaw=nan(nx,ny);polyCoefY=nan(nx,YFitOrder+1);
for ix=activeX(:).'
    ef=ridgeClean(ix,:); ys=ySampleMap(ix,:); good=isfinite(ef)&isfinite(ys);
    if nnz(good)<YFitOrder+1,continue;end
    yc=mean(ys(good));yscale=max(abs(ys(good)-yc));if yscale==0,yscale=1;end
    pY=polyfit((ys(good)-yc)/yscale,ef(good),YFitOrder);polyCoefY(ix,:)=pY;
    EFsurfaceRaw(ix,:)=polyval(pY,(y-yc)/yscale);
end

% x rows outside the circle have no FD fits. Extrapolate the already-built
% full-y polynomial surface along x so EVERY x row obtains an EF curve.
rowGood=all(isfinite(EFsurfaceRaw),2);
rowBad=~rowGood;
if any(rowBad)
    if nnz(rowGood)<2,error('Too few valid x rows to extrapolate EF surface.');end
    for iy=1:ny
        EFsurfaceRaw(rowBad,iy)=interp1(x(rowGood),EFsurfaceRaw(rowGood,iy),x(rowBad),'linear','extrap');
    end
end

% Final smoothing is applied to the COMPLETE extrapolated EF surface.
EFsurface=EFsurfaceRaw;
if FinalSmooth(1)>1
    try,EFsurface=smoothdata(EFsurface,1,'gaussian',FinalSmooth(1));
    catch,EFsurface=movmean(EFsurface,FinalSmooth(1),1);end
end
if FinalSmooth(2)>1
    try,EFsurface=smoothdata(EFsurface,2,'gaussian',FinalSmooth(2));
    catch,EFsurface=movmean(EFsurface,FinalSmooth(2),2);end
end

% CenterK is only the reference energy. shiftFit is defined on the FULL map.
[~,ix0]=min(abs(x-CenterK(1)));[~,iy0]=min(abs(y-CenterK(2)));
if ~isfinite(EFsurface(ix0,iy0)),error('No valid EF surface at CenterK.');end
EReference=EFsurface(ix0,iy0);
shiftFit=EFsurface-EReference;

% Flatten the COMPLETE original cube, including points outside the fitting circle.
Vflat=nan(size(Vuse),'like',Vuse);
for ix=1:nx
    for iy=1:ny
        spec=squeeze(Vuse(ix,iy,:));good=isfinite(spec);if nnz(good)<2,continue;end
        if any(~good),spec=interp1(z(good),spec(good),z,'linear','extrap');end
        Vflat(ix,iy,:)=interp1(z,spec,z+sgn*shiftFit(ix,iy),interpMethod,extrapValue);
    end
end
Sflat=S;if backperm,Sflat.value=permute(Vflat,[2 1 3]);else,Sflat.value=Vflat;end
info=struct('EnergyWindow',EW,'YFitPoints',YFitPoints,'RegionSize',RegionSize,'SmoothPts',SmoothPts,...
    'RemoveSpikes',RemoveSpikes,'SpikeThreshold',SpikeThreshold,'spikeMask',spikeMask,'ridgeClean',ridgeClean,...
    'YFitOrder',YFitOrder,'FinalSmooth',FinalSmooth,'CenterK',CenterK,'Radius',Radius,'roiMask',roiMask,...
    'ReferenceEnergy',EReference,'iyCentersMap',iyCentersMap,'ySampleMap',ySampleMap,'activeX',activeX,...
    'fitTemperature',fitTemperature,'fitResolution',fitResolution,'fitA0',fitA0,'fitE0',fitE0,'fitV0',fitV0,...
    'fitBackground',fitBackground,'fitRMSE',fitRMSE,'fitEDC',fitEDC,'fitModel',fitModel,'polyCoefY',polyCoefY,...
    'EFsurfaceRaw',EFsurfaceRaw,'EFsurface',EFsurface);
if doPlot
    figure('Color','w','Name','EF correction diagnostics');
    subplot(2,2,1);imagesc(1:YFitPoints,x,ridgeClean);axis xy;colorbar;xlabel('y fit slot');ylabel('k_x');title('Spike-cleaned FD E_F');
    subplot(2,2,2);imagesc(y,x,EFsurfaceRaw);axis xy;colorbar;xlabel('k_y');ylabel('k_x');title(sprintf('Independent y-polynomial, order=%d',YFitOrder));
    subplot(2,2,3);imagesc(y,x,EFsurface);axis xy;colorbar;xlabel('k_y');ylabel('k_x');title(sprintf('Final smooth [%d %d]',FinalSmooth));
    subplot(2,2,4);imagesc(y,x,shiftFit);axis xy;colorbar;xlabel('k_y');ylabel('k_x');title('Final shift map');
end
end

function yData=fdDistribution(xData,coef)
Ef=coef(1);kT=8.617e-5*coef(2);res=coef(3);a0=coef(4);E0=coef(5);V0=coef(6);bk=coef(7);
M=length(xData);N=floor(M/5);step=(xData(end)-xData(1))/length(xData);maxX=max(xData);minX=min(xData);
xDataLeft=minX-N*step:step:xData(1)-step;xDataRight=xData(end)+step:step:maxX+N*step;xDataExt=[xDataLeft,xData,xDataRight];
yFDD=(-a0*(xDataExt-E0)+V0)./(exp((xDataExt-Ef)/kT)+1)+bk;
xResFunc=-N*step:step:N*step;yResFunc=exp(-4*log(2)*xResFunc.^2/(res)^2);yResFunc=yResFunc/sum(yResFunc(:));
yFDDNew=conv(yFDD,yResFunc,'same');yData=yFDDNew(N+1:M+N);
end
