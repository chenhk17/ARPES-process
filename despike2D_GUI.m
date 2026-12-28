function despike2D_GUI(varName)
% Interactive multi-ROI despiking. Requires MATLAB R2018b+ and Image Processing Toolbox.
if nargin<1, varName=''; end
Y=[]; result=[]; name=''; rois={}; limits=[]; busy=false;
f=figure('Name','2D Despike Tool','NumberTitle','off','MenuBar','none',...
    'ToolBar','none','Units','normalized','Position',[.12 .12 .76 .76]);
ax=axes('Parent',f,'Units','normalized','Position',[.08 .13 .60 .79]);
p=uipanel(f,'Title','Despike controls','Units','normalized','Position',[.73 .05 .25 .90]);
label('Workspace variable',.93); entry=control('edit',varName,.875,[]);
control('pushbutton','Load Data',.815,@loadData);
control('pushbutton','Add ROI',.75,@addROI);
control('pushbutton','Delete ROI (choose below)',.69,@deleteROI);
roiList=control('popupmenu',{'No ROI'},.63,[]);
control('pushbutton','Clear ROIs',.57,@clearROIs);
label('Detection mode',.515);
mode=control('popupmenu',{'Bright & Dark','Bright only','Dark only'},.465,@invalidate);
label('Threshold (smaller = stronger)',.41);
threshold=control('edit','4',.36,@invalidate);
label('Smoothing strength',.305);
strength=control('popupmenu',{'None','Weak','Medium (original)','Strong'},.255,@invalidate);
set(strength,'Value',3);
control('pushbutton','Preview',.19,@preview);
control('pushbutton','Show Original',.13,@original);
control('pushbutton','Save Result',.07,@saveResult);
status=uicontrol(f,'Style','text','Units','normalized','Position',[.05 .01 .65 .055],...
    'HorizontalAlignment','left','String','Load a workspace variable.');
if ~isempty(varName), loadData(); end
    function h=control(style,str,y,cb)
        h=uicontrol(p,'Style',style,'String',str,'Units','normalized',...
            'Position',[.06 y .88 .048],'FontSize',10);
        if ~isempty(cb), set(h,'Callback',cb); end
    end
    function label(str,y)
        control('text',str,y,[]);
    end
    function loadData(varargin)
        if busy, return; end
        try
            n=strtrim(get(entry,'String'));
            if ~isvarname(n), error('Enter a valid workspace variable name.'); end
            d=evalin('base',n);
            validateattributes(d.x,{'numeric'},{'vector','real','finite','nonempty'});
            validateattributes(d.y,{'numeric'},{'vector','real','finite','nonempty'});
            validateattributes(d.value,{'numeric'},{'2d','real','nonempty'});
            if ~isequal(size(d.value),[numel(d.x),numel(d.y)])
                error('Expected size(value) = [numel(x), numel(y)].'); end
            if numel(d.x)<2 || numel(d.y)<2 || ...
                ~(all(diff(d.x)>0)||all(diff(d.x)<0)) || ...
                ~(all(diff(d.y)>0)||all(diff(d.y)<0))
                error('Axes must be strictly monotonic and contain at least two points.'); end
            clearROIs(); Y=d; name=n; result=[]; limits=[];
            cla(ax); drawData(Y); limits=caxis(ax); set(status,'String',['Loaded: ' name]);
        catch ME, errordlg(ME.message,'Load error'); end
    end
    function drawData(d)
        % Surface preserves nonuniform physical coordinates; transpose matches source storage.
        old=findobj(ax,'Tag','DespikeImage');
        if isempty(old)
            [X,Z]=meshgrid(double(d.x(:)),double(d.y(:)));
            surface(ax,X,Z,zeros(size(X)),double(d.value.'),'EdgeColor','none',...
                'FaceColor','texturemap','Tag','DespikeImage');
            view(ax,2); axis(ax,'tight'); set(ax,'YDir','normal');
            xlabel(ax,'x'); ylabel(ax,'y'); colormap(ax,parula); colorbar(ax); hold(ax,'on');
        else
            set(old,'CData',double(d.value.'));
        end
        if ~isempty(limits), caxis(ax,limits); end
    end
    function addROI(varargin)
        if isempty(Y)||busy, return; end
        busy=true;
        try
            r=drawrectangle(ax,'Color',[1 .85 .1]);
            if isvalid(r) && all(r.Position(3:4)>0)
                rois{end+1}=r;
                addlistener(r,'ROIMoved',@invalidate);
                addlistener(r,'DeletingROI',@roiDeleting);
                refreshList(); invalidate();
            elseif isvalid(r), delete(r); end
        catch ME, set(status,'String',ME.message); end
        busy=false;
    end
    function roiDeleting(src,~)
        rois=rois(~cellfun(@(r) isequal(r,src),rois));
        refreshList(); invalidate();
    end
    function refreshList()
        rois=rois(cellfun(@isvalid,rois));
        if isempty(rois), s={'No ROI'}; else
            s=arrayfun(@(k) sprintf('ROI %d',k),1:numel(rois),'UniformOutput',false);
            for k=1:numel(rois), rois{k}.Label=s{k}; end
        end
        set(roiList,'Value',1,'String',s);
    end
    function deleteROI(varargin)
        if busy||isempty(rois), return; end
        k=get(roiList,'Value'); r=rois{k}; rois(k)=[]; delete(r); refreshList(); invalidate();
    end
    function clearROIs(varargin)
        if busy, return; end
        rr=rois; rois={};
        for k=1:numel(rr), if isvalid(rr{k}), delete(rr{k}); end, end
        refreshList(); invalidate();
    end
    function invalidate(varargin)
        result=[];
        if ~isempty(Y), drawData(Y); title(ax,'Original'); end
        set(status,'String','Settings changed. Click Preview.');
    end
    function original(varargin)
        if ~isempty(Y)&&~busy, drawData(Y); title(ax,'Original'); end
    end
    function ok=preview(varargin)
        ok=false;
        if busy||isempty(Y)||isempty(rois), set(status,'String','Load data and add at least one ROI.'); return; end
        t=str2double(get(threshold,'String'));
        if ~isfinite(t)||t<=0, errordlg('Threshold must be positive.'); return; end
        try
            d=Y; changed=false(size(Y.value)); detected=changed;
            for k=1:numel(rois)
                pos=rois{k}.Position;
                [~,a]=min(abs(Y.x-pos(1))); [~,b]=min(abs(Y.x-pos(1)-pos(3)));
                [~,c]=min(abs(Y.y-pos(2))); [~,e]=min(abs(Y.y-pos(2)-pos(4)));
                ix=min(a,b):max(a,b); iy=min(c,e):max(c,e);
                if numel(ix)<3||numel(iy)<3, error('ROI %d is too small (minimum 3 x 3 pixels).',k); end
                [w,m,q]=cleanRegion(double(Y.value(ix,iy)),t,get(mode,'Value'),get(strength,'Value'));
                % Each ROI uses original data. Last ROI wins only on affected overlap pixels.
                block=d.value(ix,iy); block(m)=cast(w(m),class(block)); d.value(ix,iy)=block;
                changed(ix,iy)=changed(ix,iy)|m; detected(ix,iy)=detected(ix,iy)|q;
            end
            result=d; drawData(result); title(ax,'Processed');
            set(status,'String',sprintf('%d ROIs | %d detected | %d affected pixels',numel(rois),nnz(detected),nnz(changed))); ok=true;
        catch ME, result=[]; errordlg(ME.message,'Preview error'); end
    end
    function saveResult(varargin)
        if busy, return; end
        if ~preview(), return; end
        n=[name '_despike'];
        if evalin('base',sprintf('exist(''%s'',''var'')',n))
            if ~strcmp(questdlg(['Overwrite ' n '?'],'Save','Yes','No','No'),'Yes'), return; end
        end
        assignin('base',n,result); set(status,'String',['Saved to workspace: ' n]);
    end
end

function [w,affected,mask]=cleanRegion(w,t,mode,strength)
valid=isfinite(w); [nr,nc]=size(w);
a=max(1,round(nr*.15)); b=max(1,round(nc*.15));
bg=false(nr,nc); bg(1:a,:)=true; bg(end-a+1:end,:)=true;
bg(:,1:b)=true; bg(:,end-b+1:end)=true;
p=w(bg&valid); if isempty(p), error('ROI has no finite background pixels.'); end
center=median(p); scale=median(abs(p-center));
if scale==0, scale=std(p); end
if scale==0, scale=eps(max(1,abs(center))); end
hi=valid & w>center+t*scale; lo=valid & w<center-t*scale;
switch mode
    case 1, mask=hi|lo;
    case 2, mask=hi;
    case 3, mask=lo;
end
w(mask)=center; affected=mask;
if strength==1 || ~any(mask(:)), return; end
sizes=[1 3 7 11]; sigmas=[0 0.8 2 3]; radii=[0 1 2 4];
h=fspecial('gaussian',[sizes(strength) sizes(strength)],sigmas(strength));
tmp=w; tmp(~valid)=0;
sm=imfilter(tmp,h,'symmetric')./max(imfilter(double(valid),h,'symmetric'),eps);
affected=imdilate(mask,strel('disk',radii(strength),0)) & valid;
w(affected)=sm(affected);
end
