
function app = flattenEF_2D_gui()
% FLATTENEF_2D_GUI
% GUI for 2D Fermi-reference flattening.
%
% Start:
%   flattenEF_2D_gui
%
% Enter Reference and Target variable names in the GUI.
% Data are loaded directly from the MATLAB base workspace.
% No data_browser is required.
%
% Required data fields:
%   data.x
%   data.y
%   data.value

%% Initialize data and variable names

Ref = [];
Target = [];

RefName = '';
TargetName = '';

refFlatName = '';
targetFlatName = '';
efRawName = '';
shiftName = '';
infoName = '';
splineName = '';

x = [];
E = [];

%% Main window

f = uifigure('Name','2D Fermi Reference Flattening','Position',[70 70 1380 780]);

main = uigridlayout(f,[2 2]);
main.ColumnWidth = {570,'1x'};
main.RowHeight = {100,'1x'};
main.Padding = [10 10 10 10];
main.ColumnSpacing = 10;
main.RowSpacing = 8;

%% Workspace data panel

dataPanel = uipanel(main,'Title','Workspace Data');
dataPanel.Layout.Row = 1;
dataPanel.Layout.Column = [1 2];

dataGrid = uigridlayout(dataPanel,[2 4]);
dataGrid.ColumnWidth = {110,'1x',120,280};
dataGrid.RowHeight = {28,28};
dataGrid.Padding = [7 5 7 5];
dataGrid.RowSpacing = 5;
dataGrid.ColumnSpacing = 8;

%% Reference data name

makeLabel(dataGrid,'Reference data',1);

eRefName = makeText(dataGrid,'',1);
eRefName.Placeholder = 'Enter Fermi reference variable name';

%% Target data name

makeLabel(dataGrid,'Target data',2);

eTargetName = makeText(dataGrid,'',2);
eTargetName.Placeholder = 'Enter target variable name';

%% Load data button

btnLoad = uibutton(dataGrid,'push','Text','Load Data','FontWeight','bold');
btnLoad.Layout.Row = [1 2];
btnLoad.Layout.Column = 3;

%% Data information

labRefInfo = uilabel(dataGrid,'Text','Reference not loaded','FontColor',[0.5 0.5 0.5]);
labRefInfo.Layout.Row = 1;
labRefInfo.Layout.Column = 4;

labTargetInfo = uilabel(dataGrid,'Text','Target not loaded','FontColor',[0.5 0.5 0.5]);
labTargetInfo.Layout.Row = 2;
labTargetInfo.Layout.Column = 4;

%% Left area

left = uigridlayout(main,[2 1]);
left.Layout.Row = 2;
left.Layout.Column = 1;
left.RowHeight = {'1x',100};
left.RowSpacing = 8;
left.Padding = [0 0 0 0];

%% Parameter panels

paramArea = uigridlayout(left,[1 2]);
paramArea.Layout.Row = 1;
paramArea.Layout.Column = 1;
paramArea.ColumnWidth = {'1x','1x'};
paramArea.ColumnSpacing = 8;
paramArea.Padding = [0 0 0 0];

%% Sampling / EF Curve panel

panelA = uipanel(paramArea,'Title','Sampling / EF Curve');
panelA.Layout.Row = 1;
panelA.Layout.Column = 1;

gridA = uigridlayout(panelA,[11 2]);
gridA.ColumnWidth = {145,'1x'};
gridA.RowHeight = repmat({28},1,11);
gridA.Padding = [7 7 7 7];
gridA.RowSpacing = 5;

%% Fit every

makeLabel(gridA,'Fit every',1);
eEvery = makeNum(gridA,1,1);

%% Integration width

makeLabel(gridA,'Integration width (degree)',2);
eInt = makeNum(gridA,2,2);

%% Remove spikes

makeLabel(gridA,'Remove spikes',3);

eRemove = uicheckbox(gridA,'Text','Enabled','Value',true);
eRemove.Layout.Row = 3;
eRemove.Layout.Column = 2;

%% Spike threshold

makeLabel(gridA,'Spike threshold',4);
eSpike = makeNum(gridA,0.010,4);

%% Ridge smooth

makeLabel(gridA,'Ridge smooth',5);
eRidgeSmooth = makeNum(gridA,3,5);

%% Curve method

makeLabel(gridA,'Curve method',6);

eCurveMethod = uidropdown(gridA,'Items',{'Polynomial','Spline'},'Value','Polynomial');
eCurveMethod.Layout.Row = 6;
eCurveMethod.Layout.Column = 2;

%% Polynomial order

makeLabel(gridA,'Polynomial order',7);
eOrder = makeNum(gridA,2,7);

%% Reference note

noteRef = uilabel(gridA,'Text','Reference EF = EF at angle nearest 0','FontWeight','bold');
noteRef.Layout.Row = 8;
noteRef.Layout.Column = [1 2];

%% Fit count

labCount = uilabel(gridA,'Text','No data loaded','FontWeight','bold');
labCount.Layout.Row = 9;
labCount.Layout.Column = [1 2];

%% Output spline name

labSplineName = uilabel(gridA,'Text','Spline export: --','FontColor',[0.25 0.25 0.25]);
labSplineName.Layout.Row = 10;
labSplineName.Layout.Column = [1 2];

%% Reference EF display

labEF = uilabel(gridA,'Text','Reference EF: -- eV','FontWeight','bold');
labEF.Layout.Row = 11;
labEF.Layout.Column = [1 2];

%% Energy / FD Fit panel

panelB = uipanel(paramArea,'Title','Energy / FD Fit');
panelB.Layout.Row = 1;
panelB.Layout.Column = 2;

gridB = uigridlayout(panelB,[9 2]);
gridB.ColumnWidth = {125,'1x'};
gridB.RowHeight = repmat({28},1,9);
gridB.Padding = [7 7 7 7];
gridB.RowSpacing = 5;

%% Energy min

makeLabel(gridB,'Energy min',1);
eEmin = makeNum(gridB,2.685,1);

%% Energy max

makeLabel(gridB,'Energy max',2);
eEmax = makeNum(gridB,2.71,2);

%% Energy smooth

makeLabel(gridB,'Energy smooth',3);
eSmooth = makeNum(gridB,5,3);

%% Temperature

makeLabel(gridB,'Temperature init',4);
eT = makeNum(gridB,12,4);

%% Resolution

makeLabel(gridB,'Resolution init',5);
eRes = makeNum(gridB,0.015,5);

%% Temperature bounds

makeLabel(gridB,'Temperature bounds',6);
eTb = makeText(gridB,'[1 20]',6);

%% Resolution bounds

makeLabel(gridB,'Resolution bounds',7);
eRb = makeText(gridB,'[0.001 0.05]',7);

%% Notes

note1 = uilabel(gridB,'Text','Ridge smooth is BEFORE polynomial/spline','FontWeight','bold');
note1.Layout.Row = 8;
note1.Layout.Column = [1 2];

note2 = uilabel(gridB,'Text','No smoothing after polynomial/spline','FontColor',[0.35 0.35 0.35]);
note2.Layout.Row = 9;
note2.Layout.Column = [1 2];

%% Bottom area

bottom = uigridlayout(left,[2 1]);
bottom.Layout.Row = 2;
bottom.Layout.Column = 1;
bottom.RowHeight = {45,40};
bottom.RowSpacing = 4;
bottom.Padding = [0 0 0 0];

%% Run button

btn = uibutton(bottom,'push','Text','RUN 2D EF FLATTEN','FontWeight','bold','FontSize',15,'Enable','off');
btn.Layout.Row = 1;
btn.Layout.Column = 1;

%% Status

status = uilabel(bottom,'Text','Please load workspace data.','HorizontalAlignment','center','WordWrap','on');
status.Layout.Row = 2;
status.Layout.Column = 1;

%% Right result area

right = uigridlayout(main,[2 2]);
right.Layout.Row = 2;
right.Layout.Column = 2;
right.RowHeight = {'1x','1x'};
right.ColumnWidth = {'1x','1x'};
right.RowSpacing = 8;
right.ColumnSpacing = 8;

%% EF points

ax1 = uiaxes(right);
ax1.Layout.Row = 1;
ax1.Layout.Column = 1;

xlabel(ax1,'Angle (degree)');
ylabel(ax1,'E_F');
title(ax1,'FD-fitted E_F');

%% Resolution curve

ax2 = uiaxes(right);
ax2.Layout.Row = 1;
ax2.Layout.Column = 2;

xlabel(ax2,'Angle (degree)');
ylabel(ax2,'Resolution');
title(ax2,'Resolution vs Angle');

%% Flattened reference

ax3 = uiaxes(right);
ax3.Layout.Row = 2;
ax3.Layout.Column = 1;

xlabel(ax3,'E - E_F');
ylabel(ax3,'Angle (degree)');
title(ax3,'Flattened Reference');

%% Flattened target

ax4 = uiaxes(right);
ax4.Layout.Row = 2;
ax4.Layout.Column = 2;

xlabel(ax4,'E - E_F');
ylabel(ax4,'Angle (degree)');
title(ax4,'Flattened Target');

%% App structure

app = struct('Figure',f,'Ref',[],'Target',[],'RefName','','TargetName','','RefFlatName','','TargetFlatName','','SplineName','','RefFlat',[],'TargetFlat',[],'EfRaw',[],'shiftFit',[],'info',[]);

f.UserData = app;

%% Callbacks

btnLoad.ButtonPushedFcn = @(~,~)loadData();

eRefName.ValueChangedFcn = @(~,~)dataNameChanged();
eTargetName.ValueChangedFcn = @(~,~)dataNameChanged();

eEvery.ValueChangedFcn = @(~,~)updateCount();
eCurveMethod.ValueChangedFcn = @(~,~)updateCurveState();

btn.ButtonPushedFcn = @(~,~)runFit();

updateCount();
updateCurveState();

%% ============================================================
% Data name changed
% =============================================================

    function dataNameChanged()

        currentRefName = strtrim(eRefName.Value);
        currentTargetName = strtrim(eTargetName.Value);

        if ~strcmp(currentRefName,RefName) || ~strcmp(currentTargetName,TargetName)

            btn.Enable = 'off';

            labRefInfo.Text = 'Click Load Data';
            labTargetInfo.Text = 'Click Load Data';

            labRefInfo.FontColor = [0.5 0.5 0.5];
            labTargetInfo.FontColor = [0.5 0.5 0.5];

            labCount.Text = 'Please reload data';
            labSplineName.Text = 'Spline export: --';
            labEF.Text = 'Reference EF: -- eV';

            status.Text = 'Data names changed. Please click Load Data.';

        elseif ~isempty(Ref) && ~isempty(Target)

            btn.Enable = 'on';

            labRefInfo.Text = sprintf('Loaded: %d x %d points',numel(Ref.x),numel(Ref.y));
            labTargetInfo.Text = sprintf('Loaded: %d x %d points',numel(Target.x),numel(Target.y));

            labRefInfo.FontColor = [0 0.5 0];
            labTargetInfo.FontColor = [0 0.5 0];

            labSplineName.Text = ['Spline export: ' splineName];

            updateCount();

            status.Text = 'Data ready.';

        end

    end

%% ============================================================
% Read data from MATLAB base workspace
% =============================================================

    function D = readWorkspaceData(name,description)

        %% Check variable name

        if isempty(name) || ~isvarname(name)
            error('%s must be a valid MATLAB workspace variable name.',description);
        end

        %% Check variable existence

        existsFlag = evalin('base',sprintf('exist(''%s'',''var'')',name));

        if existsFlag ~= 1
            error('Variable "%s" does not exist in the base workspace.',name);
        end

        %% Read data

        D = evalin('base',name);

        %% Check data structure

        if ~isstruct(D) || ~isscalar(D) || ~all(isfield(D,{'x','y','value'}))
            error('%s must be a scalar structure containing x, y and value.',description);
        end

        %% Check x axis

        if ~isnumeric(D.x) || ~isreal(D.x) || ~isvector(D.x) || isempty(D.x)
            error('%s.x must be a nonempty real numeric vector.',name);
        end

        %% Check energy axis

        if ~isnumeric(D.y) || ~isreal(D.y) || ~isvector(D.y) || isempty(D.y)
            error('%s.y must be a nonempty real numeric vector.',name);
        end

        %% Check intensity matrix

        if ~isnumeric(D.value) || ~isreal(D.value) || ~ismatrix(D.value)
            error('%s.value must be a real numeric matrix.',name);
        end

        %% Check finite axes

        if any(~isfinite(D.x(:))) || any(~isfinite(D.y(:)))
            error('%s contains NaN or Inf in its axes.',name);
        end

        %% Check dimensions

        nxLocal = numel(D.x);
        nELocal = numel(D.y);

        if nxLocal < 2 || nELocal < 2
            error('%s must contain at least two angle and energy points.',name);
        end

        if ~isequal(size(D.value),[nxLocal nELocal]) && ~isequal(size(D.value),[nELocal nxLocal])
            error('%s.value dimensions do not match its x and y axes.',name);
        end

    end

%% ============================================================
% Load Reference and Target data
% =============================================================

    function loadData()

        btn.Enable = 'off';
        btnLoad.Enable = 'off';

        status.Text = 'Loading workspace data...';
        drawnow;

        try

            %% Read variable names

            newRefName = strtrim(eRefName.Value);
            newTargetName = strtrim(eTargetName.Value);

            %% Read workspace data

            newRef = readWorkspaceData(newRefName,'Reference data');
            newTarget = readWorkspaceData(newTargetName,'Target data');

            %% Check angle axes

            newX = double(newRef.x(:));
            newE = double(newRef.y(:));

            targetX = double(newTarget.x(:));

            tolX = 1e-10*max(1,max(abs(newX)));

            if numel(targetX) ~= numel(newX) || any(abs(targetX-newX)>tolX)
                error('Target.x must match Ref.x.');
            end

            %% Check reference energy points

            if numel(newE) < 10
                error('Reference data must contain at least 10 energy points.');
            end

            %% Generate output names

            newRefFlatName = matlab.lang.makeValidName([newRefName '_Flat']);
            newTargetFlatName = matlab.lang.makeValidName([newTargetName '_Flat']);

            newEfRawName = matlab.lang.makeValidName([newRefName '_EfRaw']);
            newShiftName = matlab.lang.makeValidName([newRefName '_shiftFit']);
            newInfoName = matlab.lang.makeValidName([newRefName '_flattenEF_info']);
            newSplineName = matlab.lang.makeValidName([newRefName '_EFsplined']);

            %% Check output names

            outputNames = {newRefFlatName,newTargetFlatName,newEfRawName,newShiftName,newInfoName,newSplineName};

            if any(ismember(outputNames,{newRefName,newTargetName}))
                error('An output variable name conflicts with an input variable name.');
            end

            if ~strcmp(newRefName,newTargetName) && strcmp(newRefFlatName,newTargetFlatName)
                error('Reference and Target output names are identical.');
            end

            %% Save loaded data

            Ref = newRef;
            Target = newTarget;

            RefName = newRefName;
            TargetName = newTargetName;

            x = newX;
            E = newE;

            refFlatName = newRefFlatName;
            targetFlatName = newTargetFlatName;

            efRawName = newEfRawName;
            shiftName = newShiftName;
            infoName = newInfoName;
            splineName = newSplineName;

            %% Initialize energy fitting window
            % Keep the original default window if it is valid.

            defaultWindow = [2.685 2.71];

            idxDefault = E >= defaultWindow(1) & E <= defaultWindow(2);

            if nnz(idxDefault) >= 10

                eEmin.Value = defaultWindow(1);
                eEmax.Value = defaultWindow(2);

            else

                if min(E) <= 0 && max(E) >= 0

                    fitMin = max(min(E),-0.12);
                    fitMax = min(max(E),0.06);

                else

                    Ecenter = median(E);
                    dE = 0.1*(max(E)-min(E));

                    fitMin = Ecenter-dE;
                    fitMax = Ecenter+dE;

                end

                idxFitDefault = E >= fitMin & E <= fitMax;

                if nnz(idxFitDefault) < 10

                    fitMin = min(E);
                    fitMax = max(E);

                end

                eEmin.Value = fitMin;
                eEmax.Value = fitMax;

            end

            %% Update data information

            labRefInfo.Text = sprintf('Loaded: %d x %d points',numel(Ref.x),numel(Ref.y));
            labTargetInfo.Text = sprintf('Loaded: %d x %d points',numel(Target.x),numel(Target.y));

            labRefInfo.FontColor = [0 0.5 0];
            labTargetInfo.FontColor = [0 0.5 0];

            labSplineName.Text = ['Spline export: ' splineName];
            labEF.Text = 'Reference EF: -- eV';

            %% Reset previous app results

            app.Ref = Ref;
            app.Target = Target;

            app.RefName = RefName;
            app.TargetName = TargetName;

            app.RefFlatName = refFlatName;
            app.TargetFlatName = targetFlatName;
            app.SplineName = splineName;

            app.RefFlat = [];
            app.TargetFlat = [];
            app.EfRaw = [];
            app.shiftFit = [];
            app.info = [];

            f.UserData = app;

            %% Clear previous plots

            cla(ax1,'reset');
            cla(ax2,'reset');
            cla(ax3,'reset');
            cla(ax4,'reset');

            xlabel(ax1,'Angle (degree)');
            ylabel(ax1,'E_F');
            title(ax1,'FD-fitted E_F');

            xlabel(ax2,'Angle (degree)');
            ylabel(ax2,'Resolution');
            title(ax2,'Resolution vs Angle');

            xlabel(ax3,'E - E_F');
            ylabel(ax3,'Angle (degree)');
            title(ax3,'Flattened Reference');

            xlabel(ax4,'E - E_F');
            ylabel(ax4,'Angle (degree)');
            title(ax4,'Flattened Target');

            %% Update GUI state

            updateCount();
            updateCurveState();

            btn.Enable = 'on';

            status.Text = 'Reference and Target loaded successfully.';

            %% Display output names

            fprintf('\n');
            fprintf('2D EF GUI output names\n');
            fprintf('----------------------\n');
            fprintf('Reference      : %s\n',RefName);
            fprintf('Target         : %s\n',TargetName);
            fprintf('Reference Flat : %s\n',refFlatName);
            fprintf('Target Flat    : %s\n',targetFlatName);
            fprintf('Spline         : %s\n\n',splineName);

        catch ME

            %% Reset data after failed loading

            Ref = [];
            Target = [];

            RefName = '';
            TargetName = '';

            x = [];
            E = [];

            refFlatName = '';
            targetFlatName = '';
            efRawName = '';
            shiftName = '';
            infoName = '';
            splineName = '';

            app.Ref = [];
            app.Target = [];

            app.RefName = '';
            app.TargetName = '';

            app.RefFlatName = '';
            app.TargetFlatName = '';
            app.SplineName = '';

            app.RefFlat = [];
            app.TargetFlat = [];
            app.EfRaw = [];
            app.shiftFit = [];
            app.info = [];

            f.UserData = app;

            btn.Enable = 'off';

            labRefInfo.Text = 'Data not loaded';
            labTargetInfo.Text = 'Data not loaded';

            labRefInfo.FontColor = [0.8 0 0];
            labTargetInfo.FontColor = [0.8 0 0];

            labCount.Text = 'No data loaded';
            labSplineName.Text = 'Spline export: --';
            labEF.Text = 'Reference EF: -- eV';

            status.Text = ['Error: ' ME.message];

            uialert(f,ME.message,'Data loading failed');

        end

        btnLoad.Enable = 'on';

    end

%% ============================================================
% GUI helpers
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

        if numel(value) ~= 2 || ~isreal(value) || any(~isfinite(value(:)))
            error('%s must be [min max].',name);
        end

        value = sort(value(:).');

    end

%% ============================================================
% Curve state
% =============================================================

    function updateCurveState()

        if strcmpi(eCurveMethod.Value,'Polynomial')

            eOrder.Enable = 'on';
            labSplineName.FontColor = [0.6 0.6 0.6];

        else

            eOrder.Enable = 'off';
            labSplineName.FontColor = [0 0 0];

        end

    end

%% ============================================================
% Fit count
% =============================================================

    function updateCount()

        if isempty(x)

            labCount.Text = 'No data loaded';
            return;

        end

        if ~strcmp(strtrim(eRefName.Value),RefName) || ~strcmp(strtrim(eTargetName.Value),TargetName)

            labCount.Text = 'Please reload data';
            return;

        end

        every = max(1,round(eEvery.Value));

        ids = 1:every:numel(x);

        if ids(end) ~= numel(x)
            ids = [ids numel(x)];
        end

        labCount.Text = sprintf('FD fits: %d / %d angle points',numel(ids),numel(x));

    end

%% ============================================================
% Run EF flattening
% =============================================================

    function runFit()

        %% Check loaded data

        if isempty(Ref) || isempty(Target)

            uialert(f,'Please load Reference and Target data first.','No data');
            return;

        end

        %% Check current variable names

        if ~strcmp(strtrim(eRefName.Value),RefName) || ~strcmp(strtrim(eTargetName.Value),TargetName)

            uialert(f,'Data names have changed. Please click Load Data.','Data changed');
            return;

        end

        %% Disable controls during fitting

        btn.Enable = 'off';
        btnLoad.Enable = 'off';

        eRefName.Enable = 'off';
        eTargetName.Enable = 'off';

        status.Text = 'Running...';
        drawnow;

        try

            %% Read fitting parameters

            energyWindow = sort([eEmin.Value,eEmax.Value]);

            fitEvery = max(1,round(eEvery.Value));
            integrationWidth = abs(eInt.Value);
            smoothPts = max(1,round(eSmooth.Value));

            removeSpikes = eRemove.Value;
            spikeThreshold = eSpike.Value;
            ridgeSmooth = max(1,round(eRidgeSmooth.Value));

            curveMethod = eCurveMethod.Value;
            fitOrder = max(0,round(eOrder.Value));

            temperature0 = eT.Value;
            resolution0 = eRes.Value;

            temperatureBounds = parse2(eTb.Value,'TemperatureBounds');
            resolutionBounds = parse2(eRb.Value,'ResolutionBounds');

            %% Check energy window

            idxE = E >= energyWindow(1) & E <= energyWindow(2);

            if nnz(idxE) < 10
                error('EnergyWindow contains too few energy points.');
            end

            %% Check fitting bounds

            if temperatureBounds(1) <= 0 || temperatureBounds(1) >= temperatureBounds(2)
                error('Temperature bounds must be positive and increasing.');
            end

            if resolutionBounds(1) <= 0 || resolutionBounds(1) >= resolutionBounds(2)
                error('Resolution bounds must be positive and increasing.');
            end

            if temperature0 <= 0 || resolution0 <= 0
                error('Temperature and resolution must be positive.');
            end

            if spikeThreshold < 0
                error('Spike threshold must be nonnegative.');
            end

            %% Run original fitting function

            [RefFlat,TargetFlat,EfRaw,shiftFit,info] = flattenEF_2D_fermi_fit(Ref,Target,...
                'EnergyWindow',energyWindow,...
                'FitEvery',fitEvery,...
                'IntegrateWidth',integrationWidth,...
                'SmoothPts',smoothPts,...
                'RemoveSpikes',removeSpikes,...
                'SpikeThreshold',spikeThreshold,...
                'RidgeSmooth',ridgeSmooth,...
                'CurveMethod',curveMethod,...
                'FitOrder',fitOrder,...
                'Temperature0',temperature0,...
                'Resolution0',resolution0,...
                'TemperatureBounds',temperatureBounds,...
                'ResolutionBounds',resolutionBounds,...
                'DoPlot',false);

            %% Store results in app

            app.RefFlat = RefFlat;
            app.TargetFlat = TargetFlat;

            app.EfRaw = EfRaw;
            app.shiftFit = shiftFit;
            app.info = info;

            f.UserData = app;

            %% Display Reference EF

            labEF.Text = sprintf('Reference EF: %.8f eV',info.ReferenceEF);

            %% Plot fitted EF points

            cla(ax1);

            plot(ax1,info.xFit,info.EfRaw,'o');
            hold(ax1,'on');

            plot(ax1,info.xFit,info.EfClean,'s-');

            plot(ax1,info.xFit,info.EfSmooth,'d-','LineWidth',1.2);

            plot(ax1,x,info.EFcurve,'-','LineWidth',1.5);

            yline(ax1,info.ReferenceEF,'k--');

            hold(ax1,'off');

            xlabel(ax1,'Angle (degree)');
            ylabel(ax1,'E_F');

            title(ax1,sprintf('%s EF curve',info.CurveDescription));

            legend(ax1,'Raw FD fit','Spike cleaned','Ridge smooth',info.CurveDescription,'Reference EF','Location','best');

            %% Resolution curve

            cla(ax2);

            plot(ax2,info.xFit,info.fitResolution,'o-','LineWidth',1.2,'MarkerSize',5);

            xlabel(ax2,'Angle (degree)');
            ylabel(ax2,'Resolution');

            title(ax2,'Fitted Resolution vs Angle');

            grid(ax2,'on');

            %% Flattened Reference

            [VrefPlot,ErefPlot] = orientForPlot(RefFlat);

            cla(ax3);

            imagesc(ax3,ErefPlot,RefFlat.x(:),VrefPlot);

            axis(ax3,'xy');
            colorbar(ax3);

            xline(ax3,0,'w--','LineWidth',1.2);

            xlabel(ax3,'E - E_F');
            ylabel(ax3,'Angle (degree)');

            title(ax3,'Flattened Reference');

            %% Flattened Target

            [VtargetPlot,EtargetPlot] = orientForPlot(TargetFlat);

            cla(ax4);

            imagesc(ax4,EtargetPlot,TargetFlat.x(:),VtargetPlot);

            axis(ax4,'xy');
            colorbar(ax4);

            xline(ax4,0,'w--','LineWidth',1.2);

            xlabel(ax4,'E - E_F');
            ylabel(ax4,'Angle (degree)');

            title(ax4,'Flattened Target');

            %% Export to MATLAB base workspace

            assignin('base',refFlatName,RefFlat);
            assignin('base',targetFlatName,TargetFlat);

            assignin('base',efRawName,EfRaw);
            assignin('base',shiftName,shiftFit);
            assignin('base',infoName,info);

            %% Export spline curve

            isSpline = strcmpi(curveMethod,'Spline');

            if isSpline

                EFspline2D = info.EFcurve;

                assignin('base',splineName,EFspline2D);

            end

            %% Verify exports

            checkExport(refFlatName);
            checkExport(targetFlatName);
            checkExport(efRawName);
            checkExport(shiftName);
            checkExport(infoName);

            if isSpline
                checkExport(splineName);
            end

            %% Command Window message

            fprintf('\n');
            fprintf('Exported to base workspace:\n');

            fprintf('  %s\n',refFlatName);
            fprintf('  %s\n',targetFlatName);
            fprintf('  %s\n',efRawName);
            fprintf('  %s\n',shiftName);
            fprintf('  %s\n',infoName);

            if isSpline
                fprintf('  %s\n',splineName);
            end

            fprintf('\n');

            %% Update status

            if isSpline

                status.Text = sprintf('Done. Exported: %s, %s, spline: %s',refFlatName,targetFlatName,splineName);

            else

                status.Text = sprintf('Done. Exported: %s, %s',refFlatName,targetFlatName);

            end

        catch ME

            status.Text = ['Error: ' ME.message];

            fprintf(2,'%s\n',getReport(ME,'extended','hyperlinks','off'));

            uialert(f,ME.message,'2D flatten failed');

        end

        %% Restore controls

        btn.Enable = 'on';
        btnLoad.Enable = 'on';

        eRefName.Enable = 'on';
        eTargetName.Enable = 'on';

    end

%% ============================================================
% Verify base-workspace export
% =============================================================

    function checkExport(variableName)

        command = sprintf('exist(''%s'',''var'')',variableName);

        existsFlag = evalin('base',command);

        if existsFlag ~= 1
            error('Failed to export variable "%s" to base workspace.',variableName);
        end

    end

%% ============================================================
% Orient data for plotting
% =============================================================

    function [Vplot,Eaxis] = orientForPlot(D)

        xx = D.x(:);
        Eaxis = D.y(:);

        if isequal(size(D.value),[numel(xx),numel(Eaxis)])

            Vplot = D.value;

        elseif isequal(size(D.value),[numel(Eaxis),numel(xx)])

            Vplot = D.value.';

        else

            error('2D data dimensions do not match x/y axes.');

        end

    end

end
