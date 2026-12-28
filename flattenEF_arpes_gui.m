
function app = flattenEF_arpes_gui()
% FLATTENEF_ARPES_GUI
% Two-column GUI for circular-ROI ARPES EF flattening.
%
% Start:
%   flattenEF_arpes_gui
%
% Enter the data variable name in the GUI and click Load Data.
% Data are loaded directly from the MATLAB base workspace.
% No data_browser is required.
%
% Required data fields:
%   S.x
%   S.y
%   S.z
%   S.value

%% Initialize data

S = [];
dataName = '';

x = [];
y = [];
z = [];

defCx = 0;
defCy = 0;
defR = 1;

%% Main window

f = uifigure('Name','ARPES EF Flattening','Position',[60 60 1380 780]);

main = uigridlayout(f,[2 2]);
main.ColumnWidth = {600,'1x'};
main.RowHeight = {65,'1x'};
main.Padding = [10 10 10 10];
main.ColumnSpacing = 10;
main.RowSpacing = 8;

%% Workspace data panel

dataPanel = uipanel(main,'Title','Workspace Data');
dataPanel.Layout.Row = 1;
dataPanel.Layout.Column = [1 2];

dataGrid = uigridlayout(dataPanel,[1 4]);
dataGrid.ColumnWidth = {80,'1x',110,300};
dataGrid.RowHeight = {28};
dataGrid.Padding = [7 5 7 5];
dataGrid.ColumnSpacing = 8;

makeLabel(dataGrid,'Data name',1);

eDataName = makeText(dataGrid,'',1);
eDataName.Placeholder = 'Enter ARPES workspace variable name';

btnLoad = uibutton(dataGrid,'push','Text','Load Data','FontWeight','bold');
btnLoad.Layout.Row = 1;
btnLoad.Layout.Column = 3;

labDataInfo = uilabel(dataGrid,'Text','No data loaded','FontColor',[0.5 0.5 0.5]);
labDataInfo.Layout.Row = 1;
labDataInfo.Layout.Column = 4;

%% LEFT: parameter area + fixed bottom controls

left = uigridlayout(main,[2 1]);
left.Layout.Row = 2;
left.Layout.Column = 1;
left.RowHeight = {'1x',90};
left.RowSpacing = 8;
left.Padding = [0 0 0 0];

%% Two columns of parameters

paramArea = uigridlayout(left,[1 2]);
paramArea.Layout.Row = 1;
paramArea.Layout.Column = 1;
paramArea.ColumnWidth = {'1x','1x'};
paramArea.ColumnSpacing = 10;
paramArea.Padding = [0 0 0 0];

panelA = uipanel(paramArea,'Title','ROI / Sampling / Spike Removal');
panelA.Layout.Row = 1;
panelA.Layout.Column = 1;

panelB = uipanel(paramArea,'Title','Energy / FD Fit / Surface');
panelB.Layout.Row = 1;
panelB.Layout.Column = 2;

gridA = uigridlayout(panelA,[10 2]);
gridA.ColumnWidth = {130,'1x'};
gridA.RowHeight = repmat({28},1,10);
gridA.Padding = [8 8 8 8];
gridA.RowSpacing = 5;

gridB = uigridlayout(panelB,[11 2]);
gridB.ColumnWidth = {135,'1x'};
gridB.RowHeight = repmat({28},1,11);
gridB.Padding = [8 8 8 8];
gridB.RowSpacing = 5;

%% LEFT COLUMN: ROI / sampling / spikes

makeLabel(gridA,'Center kx',1);
eCx = makeNum(gridA,defCx,1);

makeLabel(gridA,'Center ky',2);
eCy = makeNum(gridA,defCy,2);

makeLabel(gridA,'Radius',3);
eRad = makeNum(gridA,defR,3);

makeLabel(gridA,'Y fit points',4);
eYfit = makeNum(gridA,6,4);

makeLabel(gridA,'Region size X',5);
eRx = makeNum(gridA,1,5);

makeLabel(gridA,'Region size Y',6);
eRy = makeNum(gridA,7,6);

makeLabel(gridA,'Remove spikes',7);
eRemove = uicheckbox(gridA,'Text','Enabled','Value',true);
eRemove.Layout.Row = 7;
eRemove.Layout.Column = 2;

makeLabel(gridA,'Spike threshold',8);
eSpike = makeNum(gridA,0.010,8);

makeLabel(gridA,'Shift sign',9);
eSign = uidropdown(gridA,'Items',{'1','-1'},'Value','1');
eSign.Layout.Row = 9;
eSign.Layout.Column = 2;

labCount = uilabel(gridA,'Text','No data loaded','FontWeight','bold');
labCount.Layout.Row = 10;
labCount.Layout.Column = [1 2];

%% RIGHT COLUMN: Energy / FD / surface

makeLabel(gridB,'Energy min',1);
eEmin = makeNum(gridB,-0.12,1);

makeLabel(gridB,'Energy max',2);
eEmax = makeNum(gridB,0.06,2);

makeLabel(gridB,'Energy smooth',3);
eSmooth = makeNum(gridB,5,3);

makeLabel(gridB,'Temperature init',4);
eT = makeNum(gridB,12,4);

makeLabel(gridB,'Resolution init',5);
eRes = makeNum(gridB,0.015,5);

makeLabel(gridB,'Temperature bounds',6);
eTb = makeText(gridB,'[1 20]',6);

makeLabel(gridB,'Resolution bounds',7);
eRb = makeText(gridB,'[0.001 0.05]',7);

makeLabel(gridB,'Y polynomial order',8);
eOrd = makeNum(gridB,2,8);

makeLabel(gridB,'Final smooth X',9);
eFsx = makeNum(gridB,9,9);

makeLabel(gridB,'Final smooth Y',10);
eFsy = makeNum(gridB,1,10);

note = uilabel(gridB,'Text','Energy smooth = EDC; Final smooth = EF surface','FontColor',[0.35 0.35 0.35]);
note.Layout.Row = 11;
note.Layout.Column = [1 2];

%% FIXED BOTTOM: Run button

bottom = uigridlayout(left,[2 1]);
bottom.Layout.Row = 2;
bottom.Layout.Column = 1;
bottom.RowHeight = {45,28};
bottom.RowSpacing = 4;
bottom.Padding = [0 0 0 0];

btn = uibutton(bottom,'push','Text','RUN FULL FLATTEN','FontWeight','bold','FontSize',15,'Enable','off');
btn.Layout.Row = 1;
btn.Layout.Column = 1;

status = uilabel(bottom,'Text','Please load workspace data.','HorizontalAlignment','center');
status.Layout.Row = 2;
status.Layout.Column = 1;

%% RIGHT: four result axes

right = uigridlayout(main,[2 2]);
right.Layout.Row = 2;
right.Layout.Column = 2;
right.RowHeight = {'1x','1x'};
right.ColumnWidth = {'1x','1x'};
right.RowSpacing = 8;
right.ColumnSpacing = 8;

ax1 = uiaxes(right);
ax1.Layout.Row = 1;
ax1.Layout.Column = 1;
title(ax1,'Circular ROI');

ax2 = uiaxes(right);
ax2.Layout.Row = 1;
ax2.Layout.Column = 2;
title(ax2,'Independent y-polynomial');

ax3 = uiaxes(right);
ax3.Layout.Row = 2;
ax3.Layout.Column = 1;
title(ax3,'Final smoothed E_F');

ax4 = uiaxes(right);
ax4.Layout.Row = 2;
ax4.Layout.Column = 2;
title(ax4,'Final shift map');

%% App structure

app = struct('Figure',f,'S',[],'dataName','','Sflat',[],'ridgeRaw',[],'shiftFit',[],'info',[]);

f.UserData = app;

%% Callbacks

btnLoad.ButtonPushedFcn = @(~,~)loadData();
eDataName.ValueChangedFcn = @(~,~)dataNameChanged();

eCx.ValueChangedFcn = @(~,~)updateCount();
eCy.ValueChangedFcn = @(~,~)updateCount();
eRad.ValueChangedFcn = @(~,~)updateCount();
eYfit.ValueChangedFcn = @(~,~)updateCount();

btn.ButtonPushedFcn = @(~,~)runFit();

updateCount();

%% ============================================================
% Data name changed
% =============================================================

    function dataNameChanged()

        currentName = strtrim(eDataName.Value);

        if ~strcmp(currentName,dataName)

            btn.Enable = 'off';

            labDataInfo.Text = 'Click Load Data';
            labDataInfo.FontColor = [0.5 0.5 0.5];

            labCount.Text = 'Please reload data';

            status.Text = 'Data name changed. Please click Load Data.';

        elseif ~isempty(S)

            btn.Enable = 'on';

            labDataInfo.Text = sprintf('Loaded: %d x %d x %d',numel(x),numel(y),numel(z));
            labDataInfo.FontColor = [0 0.5 0];

            updateCount();

            status.Text = 'Data ready.';

        end

    end

%% ============================================================
% Load data from MATLAB base workspace
% =============================================================

    function loadData()

        btn.Enable = 'off';
        btnLoad.Enable = 'off';
        eDataName.Enable = 'off';

        status.Text = 'Loading workspace data...';
        drawnow;

        try

            %% Read variable name

            name = strtrim(eDataName.Value);

            if isempty(name) || ~isvarname(name)
                error('Please enter a valid MATLAB workspace variable name.');
            end

            %% Check variable existence

            existsFlag = evalin('base',sprintf('exist(''%s'',''var'')',name));

            if existsFlag ~= 1
                error('Variable "%s" does not exist in the base workspace.',name);
            end

            %% Read workspace data

            candidate = evalin('base',name);

            %% Check data structure

            if ~isstruct(candidate) || ~isscalar(candidate) || ~all(isfield(candidate,{'x','y','z','value'}))
                error('Data must be a scalar structure containing x, y, z and value.');
            end

            %% Check axes

            if ~isnumeric(candidate.x) || ~isreal(candidate.x) || ~isvector(candidate.x) || isempty(candidate.x)
                error('data.x must be a nonempty real numeric vector.');
            end

            if ~isnumeric(candidate.y) || ~isreal(candidate.y) || ~isvector(candidate.y) || isempty(candidate.y)
                error('data.y must be a nonempty real numeric vector.');
            end

            if ~isnumeric(candidate.z) || ~isreal(candidate.z) || ~isvector(candidate.z) || isempty(candidate.z)
                error('data.z must be a nonempty real numeric vector.');
            end

            %% Read axes

            xNew = double(candidate.x(:));
            yNew = double(candidate.y(:));
            zNew = double(candidate.z(:));

            if any(~isfinite(xNew)) || any(~isfinite(yNew)) || any(~isfinite(zNew))
                error('Data axes must contain finite values.');
            end

            nx = numel(xNew);
            ny = numel(yNew);
            nz = numel(zNew);

            if nx < 2 || ny < 2 || nz < 2
                error('ARPES data must contain at least two points along each axis.');
            end

            %% Check intensity data

            if ~isnumeric(candidate.value) || ~isreal(candidate.value) || ndims(candidate.value) ~= 3
                error('data.value must be a real numeric 3D array.');
            end

            if ~isequal(sort(size(candidate.value)),sort([nx ny nz]))
                error('data.value dimensions do not match the x, y and z axes.');
            end

            %% Calculate default ROI center

            defCxNew = median(xNew);
            defCyNew = median(yNew);

            %% Calculate default ROI radius

            defRNew = 0.8*min([defCxNew-min(xNew),max(xNew)-defCxNew,defCyNew-min(yNew),max(yNew)-defCyNew]);

            if ~(defRNew > 0)
                defRNew = 0.25*min(max(xNew)-min(xNew),max(yNew)-min(yNew));
            end

            if ~(defRNew > 0)
                error('Cannot initialize a valid circular ROI.');
            end

            %% Calculate default energy fitting window

            if min(zNew) <= 0 && max(zNew) >= 0

                fitMinNew = max(min(zNew),-0.12);
                fitMaxNew = min(max(zNew),0.06);

            else

                Ecenter = median(zNew);
                dE = 0.1*(max(zNew)-min(zNew));

                fitMinNew = Ecenter-dE;
                fitMaxNew = Ecenter+dE;

            end

            idxEnergy = zNew >= fitMinNew & zNew <= fitMaxNew;

            if fitMinNew >= fitMaxNew || nnz(idxEnergy) < 10

                fitMinNew = min(zNew);
                fitMaxNew = max(zNew);

            end

            %% Save loaded data

            S = candidate;
            dataName = name;

            x = xNew;
            y = yNew;
            z = zNew;

            %% Update GUI parameters

            eCx.Value = defCxNew;
            eCy.Value = defCyNew;
            eRad.Value = defRNew;

            eEmin.Value = fitMinNew;
            eEmax.Value = fitMaxNew;

            %% Reset previous app results

            app.S = S;
            app.dataName = dataName;

            app.Sflat = [];
            app.ridgeRaw = [];
            app.shiftFit = [];
            app.info = [];

            f.UserData = app;

            %% Clear previous result plots

            cla(ax1,'reset');
            cla(ax2,'reset');
            cla(ax3,'reset');
            cla(ax4,'reset');

            title(ax1,'Circular ROI');
            title(ax2,'Independent y-polynomial');
            title(ax3,'Final smoothed E_F');
            title(ax4,'Final shift map');

            %% Update data information

            labDataInfo.Text = sprintf('Loaded: %d x %d x %d',nx,ny,nz);
            labDataInfo.FontColor = [0 0.5 0];

            %% Update GUI state

            btn.Enable = 'on';

            updateCount();

            status.Text = sprintf('Loaded "%s".',dataName);

            fprintf('\n');
            fprintf('ARPES data loaded: %s\n',dataName);
            fprintf('Data dimensions: %d x %d x %d\n',nx,ny,nz);
            fprintf('ROI center: %.6g, %.6g\n',defCxNew,defCyNew);
            fprintf('ROI radius: %.6g\n',defRNew);
            fprintf('Energy window: %.6g to %.6g\n\n',fitMinNew,fitMaxNew);

        catch ME

            %% Reset data after failed loading

            S = [];
            dataName = '';

            x = [];
            y = [];
            z = [];

            app.S = [];
            app.dataName = '';

            app.Sflat = [];
            app.ridgeRaw = [];
            app.shiftFit = [];
            app.info = [];

            f.UserData = app;

            btn.Enable = 'off';

            labDataInfo.Text = 'Load failed';
            labDataInfo.FontColor = [0.8 0 0];

            labCount.Text = 'No data loaded';

            status.Text = ['Error: ' ME.message];

            uialert(f,ME.message,'Data loading failed');

        end

        btnLoad.Enable = 'on';
        eDataName.Enable = 'on';

    end

%% ============================================================
% GUI helper functions
% =============================================================

    function makeLabel(parent,txt,row)

        h = uilabel(parent,'Text',txt);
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

    function v = parse2(s,name)

        v = str2num(s); %#ok<ST2NM>

        if numel(v) ~= 2 || ~isreal(v) || any(~isfinite(v(:)))
            error('%s must be [min max].',name);
        end

        v = sort(v(:).');

    end

%% ============================================================
% Update estimated number of FD fits
% =============================================================

    function updateCount()

        if isempty(S) || isempty(x)

            labCount.Text = 'No data loaded';
            return;

        end

        if ~strcmp(strtrim(eDataName.Value),dataName)

            labCount.Text = 'Please reload data';
            return;

        end

        cx = eCx.Value;
        R = eRad.Value;

        yFits = max(2,round(eYfit.Value));

        if R <= 0

            labCount.Text = 'Radius must be > 0';
            return;

        end

        activeX = abs(x-cx) <= R;

        labCount.Text = sprintf('Approx. FD fits: %d x %d = %d',nnz(activeX),yFits,nnz(activeX)*yFits);

    end

%% ============================================================
% Run full EF flattening
% =============================================================

    function runFit()

        %% Check loaded data

        if isempty(S)

            uialert(f,'Please load workspace data first.','No data');
            return;

        end

        if ~strcmp(strtrim(eDataName.Value),dataName)

            uialert(f,'Data name has changed. Please click Load Data.','Data changed');
            return;

        end

        %% Disable controls during fitting

        btn.Enable = 'off';
        btnLoad.Enable = 'off';
        eDataName.Enable = 'off';

        status.Text = 'Running...';
        drawnow;

        try

            %% Read fitting parameters

            energyWindow = sort([eEmin.Value eEmax.Value]);

            yFitPoints = max(2,round(eYfit.Value));

            regionSize = [round(eRx.Value) round(eRy.Value)];

            smoothPts = max(1,round(eSmooth.Value));

            removeSpikes = eRemove.Value;
            spikeThreshold = eSpike.Value;

            yFitOrder = max(0,round(eOrd.Value));

            finalSmooth = [round(eFsx.Value) round(eFsy.Value)];

            temperature0 = eT.Value;
            resolution0 = eRes.Value;

            temperatureBounds = parse2(eTb.Value,'TemperatureBounds');
            resolutionBounds = parse2(eRb.Value,'ResolutionBounds');

            centerK = [eCx.Value eCy.Value];

            radius = eRad.Value;

            shiftSign = str2double(eSign.Value);

            %% Check fitting parameters

            if radius <= 0
                error('Radius must be greater than zero.');
            end

            if any(regionSize < 1)
                error('Region size must be at least 1.');
            end

            if any(finalSmooth < 1)
                error('Final smoothing points must be at least 1.');
            end

            if spikeThreshold < 0
                error('Spike threshold must be nonnegative.');
            end

            if temperature0 <= 0 || resolution0 <= 0
                error('Temperature and resolution must be positive.');
            end

            if temperatureBounds(1) <= 0 || temperatureBounds(1) >= temperatureBounds(2)
                error('Temperature bounds must be positive and increasing.');
            end

            if resolutionBounds(1) <= 0 || resolutionBounds(1) >= resolutionBounds(2)
                error('Resolution bounds must be positive and increasing.');
            end

            if yFitPoints < yFitOrder+1
                error('Y fit points must be at least Y polynomial order + 1.');
            end

            %% Check energy window

            idxEnergy = z >= energyWindow(1) & z <= energyWindow(2);

            if nnz(idxEnergy) < 10
                error('Energy fitting window contains too few data points.');
            end

            %% Run original fitting function

            [Sf,rr,sh,inf] = flattenEF_arpes_fermi_fit(S,...
                'EnergyWindow',energyWindow,...
                'YFitPoints',yFitPoints,...
                'RegionSize',regionSize,...
                'SmoothPts',smoothPts,...
                'RemoveSpikes',removeSpikes,...
                'SpikeThreshold',spikeThreshold,...
                'YFitOrder',yFitOrder,...
                'FinalSmooth',finalSmooth,...
                'Temperature0',temperature0,...
                'Resolution0',resolution0,...
                'TemperatureBounds',temperatureBounds,...
                'ResolutionBounds',resolutionBounds,...
                'CenterK',centerK,...
                'Radius',radius,...
                'Sign',shiftSign,...
                'DoPlot',false);

            %% Store results in app

            app.S = S;
            app.dataName = dataName;

            app.Sflat = Sf;
            app.ridgeRaw = rr;
            app.shiftFit = sh;
            app.info = inf;

            f.UserData = app;

            %% Circular ROI

            cla(ax1);

            imagesc(ax1,y,x,double(inf.roiMask));

            axis(ax1,'xy');
            colorbar(ax1);

            title(ax1,sprintf('Circular ROI; %d spikes removed',nnz(inf.spikeMask)));

            hold(ax1,'on');

            th = linspace(0,2*pi,300);

            plot(ax1,inf.CenterK(2)+inf.Radius*sin(th),inf.CenterK(1)+inf.Radius*cos(th),'w-','LineWidth',1.3);

            hold(ax1,'off');

            %% Independent y-polynomial

            cla(ax2);

            imagesc(ax2,y,x,inf.EFsurfaceRaw);

            axis(ax2,'xy');
            colorbar(ax2);

            title(ax2,sprintf('Independent y-polynomial, order=%d',inf.YFitOrder));

            %% Final smoothed EF surface

            cla(ax3);

            imagesc(ax3,y,x,inf.EFsurface);

            axis(ax3,'xy');
            colorbar(ax3);

            title(ax3,sprintf('Final smooth [%d %d]',inf.FinalSmooth(1),inf.FinalSmooth(2)));

            %% Final shift map

            cla(ax4);

            imagesc(ax4,y,x,sh);

            axis(ax4,'xy');
            colorbar(ax4);

            title(ax4,'Final shift map');

            %% Export original output variables

            assignin('base','Sflat',Sf);
            assignin('base','ridgeRaw',rr);
            assignin('base','shiftFit',sh);
            assignin('base','flattenEF_info',inf);

            %% Export variables using original data name

            flatName = matlab.lang.makeValidName([dataName '_Flat']);
            ridgeName = matlab.lang.makeValidName([dataName '_ridgeRaw']);
            shiftName = matlab.lang.makeValidName([dataName '_shiftFit']);
            infoName = matlab.lang.makeValidName([dataName '_flattenEF_info']);

            outputNames = {flatName,ridgeName,shiftName,infoName};

            if numel(unique(outputNames)) == 4 && ~any(strcmp(outputNames,dataName))

                assignin('base',flatName,Sf);
                assignin('base',ridgeName,rr);
                assignin('base',shiftName,sh);
                assignin('base',infoName,inf);

                fprintf('\n');
                fprintf('Exported to base workspace:\n');
                fprintf('  %s\n',flatName);
                fprintf('  %s\n',ridgeName);
                fprintf('  %s\n',shiftName);
                fprintf('  %s\n\n',infoName);

                status.Text = sprintf('Done. Exported: %s',flatName);

            else

                status.Text = 'Done. Results exported using default names.';

            end

        catch ME

            status.Text = ['Error: ' ME.message];

            fprintf(2,'%s\n',getReport(ME,'extended','hyperlinks','off'));

            uialert(f,ME.message,'Flatten failed');

        end

        %% Restore controls

        btn.Enable = 'on';
        btnLoad.Enable = 'on';
        eDataName.Enable = 'on';

    end

end
