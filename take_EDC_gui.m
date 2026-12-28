
function app = take_EDC_gui()
% TAKE_EDC_GUI
% Extract integrated EDCs from 2D data and optionally perform FDD fitting.
%
% Start:
%   take_EDC_gui
%
% Enter the data variable name in the GUI and click Load Data.
%
% Data format:
%   data.x     = momentum / angle
%   data.y     = energy
%   data.value = intensity
%
% No data_browser is required.

%% Initialize data

data = [];
dataName = '';
xAxis = [];
energy = [];
Vuse = [];
nx = 0;
nE = 0;

%% Default parameters

xmin0 = -2;
xmax0 = 2;
xstep0 = 2;
integration0 = 2;

normMin0 = -0.20;
normMax0 = -0.10;

fitMin0 = -0.12;
fitMax0 = 0.06;

%% Main GUI

f = uifigure('Name','EDC Extraction / FDD Fitting','Position',[60 60 1420 780]);

main = uigridlayout(f,[2 2]);
main.ColumnWidth = {620,'1x'};
main.RowHeight = {45,'1x'};
main.Padding = [10 10 10 10];
main.ColumnSpacing = 10;
main.RowSpacing = 8;

%% Data input panel

dataPanel = uipanel(main,'Title','Workspace Data');
dataPanel.Layout.Row = 1;
dataPanel.Layout.Column = [1 2];

dataGrid = uigridlayout(dataPanel,[1 4]);
dataGrid.ColumnWidth = {80,'1x',100,300};
dataGrid.Padding = [5 0 5 0];
dataGrid.ColumnSpacing = 8;

uilabel(dataGrid,'Text','Data name');

eDataName = uieditfield(dataGrid,'text','Value','','Placeholder','Enter workspace variable name');

btnLoad = uibutton(dataGrid,'push','Text','Load Data','FontWeight','bold');

labDataInfo = uilabel(dataGrid,'Text','No data loaded','FontColor',[0.5 0.5 0.5]);

%% Left area

left = uigridlayout(main,[2 1]);
left.Layout.Row = 2;
left.Layout.Column = 1;
left.RowHeight = {'1x',90};
left.RowSpacing = 8;
left.Padding = [0 0 0 0];

%% Parameter area

paramArea = uigridlayout(left,[1 2]);
paramArea.Layout.Row = 1;
paramArea.Layout.Column = 1;
paramArea.ColumnWidth = {'1x','1x'};
paramArea.ColumnSpacing = 8;
paramArea.Padding = [0 0 0 0];

%% Panel A: EDC extraction / plotting

panelA = uipanel(paramArea,'Title','EDC Extraction / Plot');
panelA.Layout.Row = 1;
panelA.Layout.Column = 1;

gridA = uigridlayout(panelA,[16 2]);
gridA.ColumnWidth = {120,'1x'};
gridA.RowHeight = repmat({27},1,16);
gridA.Padding = [7 7 7 7];
gridA.RowSpacing = 4;

%% x min

makeLabel(gridA,'x min',1);
eXmin = makeNum(gridA,xmin0,1);

%% x max

makeLabel(gridA,'x max',2);
eXmax = makeNum(gridA,xmax0,2);

%% x step

makeLabel(gridA,'x step',3);
eXstep = makeNum(gridA,xstep0,3);

%% Integration

makeLabel(gridA,'Integration +/-',4);
eIntegration = makeNum(gridA,integration0,4);

%% Normalization min

makeLabel(gridA,'Norm E min',5);
eNormMin = makeNum(gridA,normMin0,5);

%% Normalization max

makeLabel(gridA,'Norm E max',6);
eNormMax = makeNum(gridA,normMax0,6);

%% Plot amplitude

makeLabel(gridA,'Plot amplitude',7);
ePlotScale = makeNum(gridA,1,7);

%% Offset

makeLabel(gridA,'Offset',8);
eOffset = uicheckbox(gridA,'Text','Use x position','Value',true);
eOffset.Layout.Row = 8;
eOffset.Layout.Column = 2;

%% Line width

makeLabel(gridA,'Line width',9);
eLineWidth = makeNum(gridA,1.2,9);

%% Fixed color

makeLabel(gridA,'Use fixed color',10);
eUseFixedColor = uicheckbox(gridA,'Text','Enabled','Value',false);
eUseFixedColor.Layout.Row = 10;
eUseFixedColor.Layout.Column = 2;

%% Color selection

makeLabel(gridA,'Color',11);
eFixedColor = uidropdown(gridA,'Items',{'b','r','g','k','m','c'},'Value','b');
eFixedColor.Layout.Row = 11;
eFixedColor.Layout.Column = 2;

%% External figure name

makeLabel(gridA,'Figure name',12);
eFigureName = makeText(gridA,'EDC_Figure',12);

%% Axes tag

makeLabel(gridA,'Axes tag',13);
eAxesTag = makeText(gridA,'EDC_Axes',13);

%% Clear external figure

makeLabel(gridA,'External plot',14);
eClearFigure = uicheckbox(gridA,'Text','Clear before plot','Value',false);
eClearFigure.Layout.Row = 14;
eClearFigure.Layout.Column = 2;

%% EDC count

labCount = uilabel(gridA,'Text','No data loaded','FontWeight','bold');
labCount.Layout.Row = 15;
labCount.Layout.Column = [1 2];

%% Note

noteScale = uilabel(gridA,'Text','Mean intensity in Norm range = 1','FontColor',[0.35 0.35 0.35]);
noteScale.Layout.Row = 16;
noteScale.Layout.Column = [1 2];

%% Panel B: FDD fitting

panelB = uipanel(paramArea,'Title','FDD Fitting');
panelB.Layout.Row = 1;
panelB.Layout.Column = 2;

gridB = uigridlayout(panelB,[13 2]);
gridB.ColumnWidth = {115,'1x'};
gridB.RowHeight = repmat({27},1,13);
gridB.Padding = [7 7 7 7];
gridB.RowSpacing = 4;

%% Use FDD

makeLabel(gridB,'Use FDD fit',1);
eUseFDD = uicheckbox(gridB,'Text','Enabled','Value',false);
eUseFDD.Layout.Row = 1;
eUseFDD.Layout.Column = 2;

%% Fit energy min

makeLabel(gridB,'Fit E min',2);
eEmin = makeNum(gridB,fitMin0,2);

%% Fit energy max

makeLabel(gridB,'Fit E max',3);
eEmax = makeNum(gridB,fitMax0,3);

%% Energy smoothing

makeLabel(gridB,'Energy smooth',4);
eSmooth = makeNum(gridB,5,4);

%% Temperature

makeLabel(gridB,'Temperature',5);
eTemperature = makeNum(gridB,12,5);

%% Resolution

makeLabel(gridB,'Resolution',6);
eResolution = makeNum(gridB,0.015,6);

%% Temperature bounds

makeLabel(gridB,'T bounds',7);
eTbounds = makeText(gridB,'[1 20]',7);

%% Resolution bounds

makeLabel(gridB,'Res bounds',8);
eRbounds = makeText(gridB,'[0.001 0.05]',8);

%% Show EDC

makeLabel(gridB,'Show EDC',9);
eShowRaw = uicheckbox(gridB,'Text','Enabled','Value',true);
eShowRaw.Layout.Row = 9;
eShowRaw.Layout.Column = 2;

%% Show FDD fit

makeLabel(gridB,'Show FDD fit',10);
eShowFit = uicheckbox(gridB,'Text','Enabled','Value',true);
eShowFit.Layout.Row = 10;
eShowFit.Layout.Column = 2;

%% Mark EF

makeLabel(gridB,'Mark EF',11);
eMarkEF = uicheckbox(gridB,'Text','Enabled','Value',true);
eMarkEF.Layout.Row = 11;
eMarkEF.Layout.Column = 2;

%% Show EF value

makeLabel(gridB,'Show EF value',12);
eShowEFValue = uicheckbox(gridB,'Text','Enabled','Value',false);
eShowEFValue.Layout.Row = 12;
eShowEFValue.Layout.Column = 2;

%% Note

noteFDD = uilabel(gridB,'Text','EDC / FDD / EF use same color','FontColor',[0.35 0.35 0.35]);
noteFDD.Layout.Row = 13;
noteFDD.Layout.Column = [1 2];

%% Bottom area

bottom = uigridlayout(left,[2 1]);
bottom.Layout.Row = 2;
bottom.Layout.Column = 1;
bottom.RowHeight = {45,28};
bottom.RowSpacing = 4;
bottom.Padding = [0 0 0 0];

%% Run button

btn = uibutton(bottom,'push','Text','TAKE EDC / PLOT','FontWeight','bold','FontSize',15,'Enable','off');
btn.Layout.Row = 1;
btn.Layout.Column = 1;

%% Status

status = uilabel(bottom,'Text','Please load workspace data.','HorizontalAlignment','center');
status.Layout.Row = 2;
status.Layout.Column = 1;

%% Right area: GUI preview

right = uigridlayout(main,[2 1]);
right.Layout.Row = 2;
right.Layout.Column = 2;
right.RowHeight = {'2x','1x'};
right.RowSpacing = 8;

%% EDC preview

axEDC = uiaxes(right);
axEDC.Layout.Row = 1;
axEDC.Layout.Column = 1;

xlabel(axEDC,'Energy');
ylabel(axEDC,'Normalized intensity + offset');
title(axEDC,'Integrated EDCs');

%% EF preview

axEF = uiaxes(right);
axEF.Layout.Row = 2;
axEF.Layout.Column = 1;

xlabel(axEF,'x');
ylabel(axEF,'Fitted E_F');
title(axEF,'FDD fitted E_F');

%% App structure

app = struct('Figure',f,'data',[],'dataName','','xPositions',[],'EDC',[],'EfFit',[],'fitModel',[],'fitCoef',[],'scaleFactor',[],'peakIntensity',[],'ExternalFigure',[],'ExternalAxes',[]);

%% Callbacks

btnLoad.ButtonPushedFcn = @(~,~)loadData();
eDataName.ValueChangedFcn = @(~,~)dataNameChanged();

eXmin.ValueChangedFcn = @(~,~)updateCount();
eXmax.ValueChangedFcn = @(~,~)updateCount();
eXstep.ValueChangedFcn = @(~,~)updateCount();

eUseFDD.ValueChangedFcn = @(~,~)updateFDDState();
eUseFixedColor.ValueChangedFcn = @(~,~)updateColorState();

btn.ButtonPushedFcn = @(~,~)runEDC();

updateCount();
updateFDDState();
updateColorState();

%% ============================================================
% Data name changed
% =============================================================

    function dataNameChanged()

        if ~strcmp(strtrim(eDataName.Value),dataName)

            btn.Enable = 'off';
            labDataInfo.Text = 'Click Load Data';
            labDataInfo.FontColor = [0.5 0.5 0.5];
            status.Text = 'Data name changed. Please load data.';

        elseif ~isempty(data)

            btn.Enable = 'on';

        end

    end

%% ============================================================
% Load data from MATLAB base workspace
% =============================================================

    function loadData()

        btn.Enable = 'off';
        status.Text = 'Loading data...';
        drawnow;

        try

            name = strtrim(eDataName.Value);

            %% Check variable name

            if isempty(name) || ~isvarname(name)
                error('Please enter a valid workspace variable name.');
            end

            %% Check variable existence

            if ~evalin('base',sprintf('exist(''%s'',''var'')',name))
                error('Variable "%s" does not exist in the base workspace.',name);
            end

            %% Read workspace data

            candidate = evalin('base',name);

            %% Check data structure

            if ~isstruct(candidate) || ~isscalar(candidate) || ~all(isfield(candidate,{'x','y','value'}))
                error('Data must be a scalar structure containing x, y and value.');
            end

            if ~isnumeric(candidate.x) || ~isreal(candidate.x) || ~isvector(candidate.x) || isempty(candidate.x)
                error('data.x must be a nonempty real numeric vector.');
            end

            if ~isnumeric(candidate.y) || ~isreal(candidate.y) || ~isvector(candidate.y) || isempty(candidate.y)
                error('data.y must be a nonempty real numeric vector.');
            end

            if ~isnumeric(candidate.value) || ~isreal(candidate.value) || ~ismatrix(candidate.value)
                error('data.value must be a real numeric matrix.');
            end

            %% Read axes

            xNew = double(candidate.x(:));
            energyNew = double(candidate.y(:));
            Vnew = double(candidate.value);

            if any(~isfinite(xNew)) || any(~isfinite(energyNew))
                error('Data axes must contain finite values.');
            end

            nxNew = numel(xNew);
            nENew = numel(energyNew);

            %% Internally use Vuse(x,energy)

            if isequal(size(Vnew),[nxNew nENew])

                VuseNew = Vnew;

            elseif isequal(size(Vnew),[nENew nxNew])

                VuseNew = Vnew.';

            else

                error('data.value must have size [numel(data.x),numel(data.y)] or its transpose.');

            end

            %% Calculate default x range

            xminNew = max(min(xNew),-2);
            xmaxNew = min(max(xNew),2);

            if xminNew >= xmaxNew
                xminNew = min(xNew);
                xmaxNew = max(xNew);
            end

            %% Integration default

            if nxNew >= 2
                dx = median(abs(diff(xNew)));
            else
                dx = 1;
            end

            integrationNew = max(dx,2);

            %% Normalization default

            if min(energyNew) <= -0.20 && max(energyNew) >= -0.10

                normMinNew = -0.20;
                normMaxNew = -0.10;

            else

                eMin = min(energyNew);
                eMax = max(energyNew);

                normMinNew = eMin + 0.10*(eMax-eMin);
                normMaxNew = eMin + 0.30*(eMax-eMin);

            end

            idxNormNew = energyNew >= normMinNew & energyNew <= normMaxNew;

            if ~any(idxNormNew)
                normMinNew = min(energyNew);
                normMaxNew = max(energyNew);
            end

            %% FDD fitting default

            fitMinNew = max(min(energyNew),-0.12);
            fitMaxNew = min(max(energyNew),0.06);

            if fitMinNew >= fitMaxNew
                fitMinNew = min(energyNew);
                fitMaxNew = max(energyNew);
            end

            %% Save loaded data

            data = candidate;
            dataName = name;

            xAxis = xNew;
            energy = energyNew;
            Vuse = VuseNew;

            nx = nxNew;
            nE = nENew;

            %% Update GUI parameters

            eXmin.Value = xminNew;
            eXmax.Value = xmaxNew;
            eXstep.Value = 2;

            eIntegration.Value = integrationNew;

            eNormMin.Value = normMinNew;
            eNormMax.Value = normMaxNew;

            eEmin.Value = fitMinNew;
            eEmax.Value = fitMaxNew;

            %% Reset previous results

            app.data = data;
            app.dataName = dataName;

            app.xPositions = [];
            app.EDC = [];
            app.EfFit = [];
            app.fitModel = [];
            app.fitCoef = [];
            app.scaleFactor = [];
            app.peakIntensity = [];
            app.ExternalFigure = [];
            app.ExternalAxes = [];

            %% Clear GUI preview

            cla(axEDC);
            cla(axEF);

            xlabel(axEDC,'Energy');
            ylabel(axEDC,'Normalized intensity + offset');
            title(axEDC,'Integrated EDCs');

            xlabel(axEF,'x');
            ylabel(axEF,'Fitted E_F');
            title(axEF,'FDD fitted E_F');

            axEF.XTickMode = 'auto';
            axEF.YTickMode = 'auto';

            %% Update data information

            labDataInfo.Text = sprintf('Loaded: %d x %d points',nx,nE);
            labDataInfo.FontColor = [0 0.5 0];

            btn.Enable = 'on';

            updateCount();

            status.Text = sprintf('Loaded "%s".',dataName);

        catch ME

            data = [];
            dataName = '';
            xAxis = [];
            energy = [];
            Vuse = [];
            nx = 0;
            nE = 0;

            app.data = [];
            app.dataName = '';

            btn.Enable = 'off';

            labDataInfo.Text = 'Load failed';
            labDataInfo.FontColor = [0.8 0 0];

            labCount.Text = 'No data loaded';
            status.Text = ['Error: ' ME.message];

            uialert(f,ME.message,'Data loading failed');

        end

    end

%% ============================================================
% GUI helper functions
% =============================================================

    function makeLabel(parent,textValue,row)

        h = uilabel(parent,'Text',textValue);
        h.Layout.Row = row;
        h.Layout.Column = 1;

    end

    function h = makeNum(parent,value,row)

        h = uieditfield(parent,'numeric','Value',value);
        h.Layout.Row = row;
        h.Layout.Column = 2;

    end

    function h = makeText(parent,value,row)

        h = uieditfield(parent,'text','Value',value);
        h.Layout.Row = row;
        h.Layout.Column = 2;

    end

    function value = parse2(textValue,name)

        value = str2num(textValue); %#ok<ST2NM>

        if numel(value) ~= 2 || any(~isfinite(value(:))) || ~isreal(value)
            error('%s must be [min max].',name);
        end

        value = sort(value(:).');

    end

%% ============================================================
% Update EDC count
% =============================================================

    function updateCount()

        if isempty(data)

            labCount.Text = 'No data loaded';
            return;

        end

        if eXstep.Value <= 0

            labCount.Text = 'x step must be > 0';
            return;

        end

        xPositions = eXmin.Value:eXstep.Value:eXmax.Value;

        labCount.Text = sprintf('EDCs: %d',numel(xPositions));

    end

%% ============================================================
% FDD state
% =============================================================

    function updateFDDState()

        if eUseFDD.Value
            state = 'on';
        else
            state = 'off';
        end

        eEmin.Enable = state;
        eEmax.Enable = state;
        eSmooth.Enable = state;
        eTemperature.Enable = state;
        eResolution.Enable = state;
        eTbounds.Enable = state;
        eRbounds.Enable = state;
        eShowFit.Enable = state;
        eMarkEF.Enable = state;
        eShowEFValue.Enable = state;

    end

%% ============================================================
% Fixed color state
% =============================================================

    function updateColorState()

        if eUseFixedColor.Value
            eFixedColor.Enable = 'on';
        else
            eFixedColor.Enable = 'off';
        end

    end

%% ============================================================
% External axes
% =============================================================

    function [hFig,hAx] = getExternalAxes()

        figureName = strtrim(eFigureName.Value);
        axesTag = strtrim(eAxesTag.Value);

        if isempty(figureName)
            figureName = 'EDC_Figure';
        end

        if isempty(axesTag)
            axesTag = 'EDC_Axes';
        end

        %% Find external figure

        hFig = findall(groot,'Type','figure','Name',figureName);

        hFig(hFig == f) = [];

        if isempty(hFig)

            hFig = figure('Name',figureName,'NumberTitle','off','Color','w');

        else

            hFig = hFig(1);
            figure(hFig);

        end

        %% Find axes

        hAx = findall(hFig,'Type','axes','Tag',axesTag);

        if isempty(hAx)

            hAx = axes('Parent',hFig,'Tag',axesTag);

        else

            hAx = hAx(1);

        end

        %% Optional clear

        if eClearFigure.Value
            cla(hAx);
        end

        hold(hAx,'on');

    end

%% ============================================================
% Run EDC extraction
% =============================================================

    function runEDC()

        if isempty(data)

            uialert(f,'Please load workspace data first.','No data');
            return;

        end

        if ~strcmp(strtrim(eDataName.Value),dataName)

            uialert(f,'Please click Load Data first.','Data changed');
            return;

        end

        btn.Enable = 'off';
        btnLoad.Enable = 'off';
        eDataName.Enable = 'off';

        status.Text = 'Running...';
        drawnow;

        try

            %% x positions

            if eXstep.Value <= 0
                error('x step must be > 0.');
            end

            xPositions = eXmin.Value:eXstep.Value:eXmax.Value;

            if isempty(xPositions)
                error('No x positions selected.');
            end

            nEDC = numel(xPositions);

            %% Integration range

            integrationHalfRange = abs(eIntegration.Value);

            %% Normalization range

            normRange = sort([eNormMin.Value,eNormMax.Value]);

            idxNorm = find(energy >= normRange(1) & energy <= normRange(2));

            if isempty(idxNorm)
                error('Normalization energy range contains no data points.');
            end

            %% Plot amplitude

            plotScale = ePlotScale.Value;

            %% Allocate

            EDC = nan(nEDC,nE);
            EfFit = nan(1,nEDC);
            fitModel = nan(nEDC,nE);
            fitCoef = nan(nEDC,7);
            scaleFactorAll = nan(1,nEDC);
            peakIntensity = nan(1,nEDC);

            %% MATLAB automatic color order

            colorOrder = axEDC.ColorOrder;
            nColors = size(colorOrder,1);

            %% FDD setup

            useFDD = eUseFDD.Value;

            if useFDD

                fitWindow = sort([eEmin.Value,eEmax.Value]);

                idxFit = find(energy >= fitWindow(1) & energy <= fitWindow(2));

                if numel(idxFit) < 10
                    error('FDD energy window contains too few points.');
                end

                Efit = energy(idxFit).';

                Tbounds = parse2(eTbounds.Value,'Temperature bounds');
                Rbounds = parse2(eRbounds.Value,'Resolution bounds');

                if Tbounds(1) <= 0 || Tbounds(1) >= Tbounds(2)
                    error('Temperature bounds must be positive and increasing.');
                end

                if Rbounds(1) <= 0 || Rbounds(1) >= Rbounds(2)
                    error('Resolution bounds must be positive and increasing.');
                end

            end

            %% GUI preview

            cla(axEDC);
            cla(axEF);

            axEF.XTickMode = 'auto';
            axEF.YTickMode = 'auto';

            hold(axEDC,'on');

            %% External figure

            [hFig,hAx] = getExternalAxes();

            app.ExternalFigure = hFig;
            app.ExternalAxes = hAx;

            %% EDC loop

            for i = 1:nEDC

                x0 = xPositions(i);

                %% Color for this EDC

                if eUseFixedColor.Value

                    switch eFixedColor.Value

                        case 'b'
                            thisColor = [0 0 1];

                        case 'r'
                            thisColor = [1 0 0];

                        case 'g'
                            thisColor = [0 1 0];

                        case 'k'
                            thisColor = [0 0 0];

                        case 'm'
                            thisColor = [1 0 1];

                        case 'c'
                            thisColor = [0 1 1];

                        otherwise
                            thisColor = [0 0 1];

                    end

                else

                    colorIndex = mod(i-1,nColors)+1;
                    thisColor = colorOrder(colorIndex,:);

                end

                %% Integration window

                x1 = x0-integrationHalfRange;
                x2 = x0+integrationHalfRange;

                idxX = find(xAxis >= min(x1,x2) & xAxis <= max(x1,x2));

                if isempty(idxX)

                    [~,idxNearest] = min(abs(xAxis-x0));
                    idxX = idxNearest;

                end

                %% Average EDC

                block = Vuse(idxX,:);

                finiteMask = isfinite(block);
                block(~finiteMask) = 0;

                denominator = sum(finiteMask,1);
                denominator(denominator == 0) = NaN;

                yRaw = sum(block,1)./denominator;

                %% Normalization

                normData = yRaw(idxNorm);
                normData = normData(isfinite(normData));

                if isempty(normData)

                    fprintf('Warning: no finite normalization data at x=%.6g.\n',x0);
                    continue;

                end

                scaleFactor = mean(normData);

                if ~isfinite(scaleFactor) || abs(scaleFactor) < eps

                    fprintf('Warning: invalid normalization factor at x=%.6g.\n',x0);
                    continue;

                end

                scaleFactorAll(i) = scaleFactor;

                yScaled = yRaw/scaleFactor;

                EDC(i,:) = yScaled;

                %% Peak intensity

                finiteY = yScaled(isfinite(yScaled));

                if ~isempty(finiteY)

                    nTop = min(3,numel(finiteY));
                    peakIntensity(i) = mean(maxk(finiteY,nTop));

                end

                %% Offset

                if eOffset.Value
                    offset = x0;
                else
                    offset = i-1;
                end

                %% EDC display data

                yPlot = yScaled*plotScale+offset;

                %% Plot EDC

                if eShowRaw.Value

                    plot(axEDC,energy,yPlot,'-','Color',thisColor,'LineWidth',eLineWidth.Value);

                    plot(hAx,energy,yPlot,'-','Color',thisColor,'LineWidth',eLineWidth.Value);

                end

                %% Optional FDD fitting

                if useFDD

                    spec = yScaled(idxFit);

                    good = isfinite(spec);

                    if nnz(good) < 10
                        continue;
                    end

                    if any(~good)

                        spec = interp1(Efit(good),spec(good),Efit,'linear','extrap');

                    end

                    %% Energy smoothing

                    smoothPts = max(1,round(eSmooth.Value));

                    if smoothPts > 1

                        try

                            specS = smoothdata(spec,'gaussian',smoothPts);

                        catch

                            specS = movmean(spec,smoothPts);

                        end

                    else

                        specS = spec;

                    end

                    %% Initial EF

                    dIdE = gradient(specS,Efit);

                    [~,idxEdge] = min(dIdE);

                    Ef0 = Efit(idxEdge);

                    %% Occupied-side linear term

                    nOcc = max(3,round(0.30*numel(Efit)));

                    pLinear = polyfit(Efit(1:nOcc),specS(1:nOcc),1);

                    a0_init = -pLinear(1);
                    E0_init = Ef0;
                    V0_init = polyval(pLinear,E0_init);

                    %% Background

                    nHigh = max(2,round(0.15*numel(Efit)));

                    bk_init = mean(specS(end-nHigh+1:end));

                    %% Initial coefficients

                    coef0 = [Ef0,eTemperature.Value,eResolution.Value,a0_init,E0_init,V0_init,bk_init];

                    %% Bounds

                    intensityRange = max(specS)-min(specS);

                    if intensityRange <= 0

                        intensityRange = max(abs(mean(specS)),1);

                    end

                    slopeScale = intensityRange/max(fitWindow(2)-fitWindow(1),eps);

                    LB = [fitWindow(1),Tbounds(1),Rbounds(1),-20*slopeScale,fitWindow(1),min(specS)-5*intensityRange,min(specS)-5*intensityRange];

                    UB = [fitWindow(2),Tbounds(2),Rbounds(2),20*slopeScale,fitWindow(2),max(specS)+5*intensityRange,max(specS)+5*intensityRange];

                    coef0 = max(coef0,LB+1e-10.*max(abs(LB),1));
                    coef0 = min(coef0,UB-1e-10.*max(abs(UB),1));

                    %% FDD fit

                    try

                        fitOptions = optimoptions('lsqcurvefit','Display','off','MaxIterations',500,'MaxFunctionEvaluations',5000);

                        coefFit = lsqcurvefit(@(coef,xData)fdDistribution(xData,coef),coef0,Efit,specS,LB,UB,fitOptions);

                    catch ME

                        fprintf('Warning: FDD fit failed at x=%.6g: %s\n',x0,ME.message);

                        continue;

                    end

                    %% Save fit

                    EfHere = coefFit(1);

                    EfFit(i) = EfHere;

                    fitCoef(i,:) = coefFit;

                    %% Full fitted curve

                    modelFull = fdDistribution(energy.',coefFit);

                    fitModel(i,:) = modelFull;

                    %% Plot FDD

                    if eShowFit.Value

                        fitPlot = modelFull*plotScale+offset;

                        plot(axEDC,energy,fitPlot,'--','Color',thisColor,'LineWidth',1.3);

                        plot(hAx,energy,fitPlot,'--','Color',thisColor,'LineWidth',1.3);

                    end

                    %% EF position on fitted curve

                    modelAtEf = interp1(energy,modelFull,EfHere,'linear','extrap');

                    EfPlotY = modelAtEf*plotScale+offset;

                    %% EF marker

                    if eMarkEF.Value

                        plot(axEDC,EfHere,EfPlotY,'o','Color',thisColor,'MarkerFaceColor',thisColor,'MarkerSize',7,'LineWidth',1.3);

                        plot(hAx,EfHere,EfPlotY,'o','Color',thisColor,'MarkerFaceColor',thisColor,'MarkerSize',7,'LineWidth',1.3);

                    end

                    %% EF numerical value

                    if eShowEFValue.Value

                        labelText = sprintf('  %.4f',EfHere);

                        text(axEDC,EfHere,EfPlotY,labelText,'Color',thisColor,'VerticalAlignment','bottom','HorizontalAlignment','left','FontSize',9);

                        text(hAx,EfHere,EfPlotY,labelText,'Color',thisColor,'VerticalAlignment','bottom','HorizontalAlignment','left','FontSize',9);

                    end

                end

            end

            hold(axEDC,'off');

            %% External plot formatting

            xlabel(hAx,'Energy');
            ylabel(hAx,'Normalized intensity + offset');

            box(hAx,'on');

            hold(hAx,'on');

            %% EF summary

            if useFDD

                cla(axEF);

                plot(axEF,xPositions,EfFit,'o-','LineWidth',1.2,'MarkerSize',5);

                yline(axEF,0,'k:');

                xlabel(axEF,'x');
                ylabel(axEF,'Fitted E_F');
                title(axEF,'FDD fitted E_F');

                axEF.XTickMode = 'auto';
                axEF.YTickMode = 'auto';

            else

                cla(axEF);

                text(axEF,0.5,0.5,'FDD fitting disabled','Units','normalized','HorizontalAlignment','center');

                axEF.XTick = [];
                axEF.YTick = [];

            end

            %% GUI EDC formatting

            xlabel(axEDC,'Energy');
            ylabel(axEDC,'Normalized intensity + offset');

            title(axEDC,sprintf('%d EDCs; normalization [%.4g, %.4g]',nEDC,normRange(1),normRange(2)));

            %% Save app

            app.data = data;
            app.dataName = dataName;
            app.xPositions = xPositions;
            app.EDC = EDC;
            app.EfFit = EfFit;
            app.fitModel = fitModel;
            app.fitCoef = fitCoef;
            app.scaleFactor = scaleFactorAll;
            app.peakIntensity = peakIntensity;
            app.ExternalFigure = hFig;
            app.ExternalAxes = hAx;

            %% Export results

            EDC_result = struct();

            EDC_result.dataName = dataName;
            EDC_result.xPositions = xPositions;
            EDC_result.energy = energy;
            EDC_result.EDC = EDC;
            EDC_result.normRange = normRange;
            EDC_result.scaleFactor = scaleFactorAll;
            EDC_result.EfFit = EfFit;
            EDC_result.fitCoef = fitCoef;
            EDC_result.fitModel = fitModel;
            EDC_result.peakIntensity = peakIntensity;
            EDC_result.ExternalFigure = hFig;
            EDC_result.ExternalAxes = hAx;

            assignin('base','EDC_result',EDC_result);
            assignin('base','EDC_Figure',hFig);
            assignin('base','EDC_Axes',hAx);

            status.Text = sprintf('Done. %d EDCs plotted to "%s".',nEDC,hFig.Name);

        catch ME

            status.Text = ['Error: ' ME.message];

            fprintf(2,'%s\n',getReport(ME,'extended','hyperlinks','off'));

            uialert(f,ME.message,'EDC extraction failed');

        end

        %% Restore controls

        btn.Enable = 'on';
        btnLoad.Enable = 'on';
        eDataName.Enable = 'on';

    end

end

%% ============================================================
% Fermi-Dirac distribution
% =============================================================

function yData = fdDistribution(xData,coef)

Ef = coef(1);
kT = 8.617e-5*coef(2);
res = coef(3);

a0 = coef(4);
E0 = coef(5);
V0 = coef(6);
bk = coef(7);

M = length(xData);
N = floor(M/5);

step = (xData(end)-xData(1))/length(xData);

maxX = max(xData);
minX = min(xData);

xDataLeft = minX-N*step:step:xData(1)-step;

xDataRight = xData(end)+step:step:maxX+N*step;

xDataExt = [xDataLeft,xData,xDataRight];

%% Fermi-Dirac distribution

yFDD = (-a0*(xDataExt-E0)+V0)./(exp((xDataExt-Ef)/kT)+1)+bk;

%% Resolution function

xResFunc = -N*step:step:N*step;

yResFunc = exp(-4*log(2)*xResFunc.^2/res^2);

yResFunc = yResFunc/sum(yResFunc(:));

%% Convolution

yFDDNew = conv(yFDD,yResFunc,'same');

yData = yFDDNew(N+1:M+N);

end
