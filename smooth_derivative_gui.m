function app = smooth_derivative_gui()
% SMOOTH_DERIVATIVE_GUI
%
% Compare several smoothing / destriping methods before calculating
% the second derivative along x.
%
% Data format:
%   data.x
%   data.y
%   data.value
%
% Internally the program uses:
%   size(value) = [length(x), length(y)]
%
% Methods:
%   1. CSAPS
%   2. Gaussian
%   3. Savitzky-Golay
%   4. Destripe subtract
%   5. Destripe divide
%
% Outputs:
%   <dataName>_<method>_smooth
%   <dataName>_<method>_d2x
%
% Example:
%   smooth_derivative_gui

%% ============================================================
% GUI
% =============================================================

f = uifigure('Name','Smooth / Destripe / 2nd Derivative',...
    'Position',[60 60 1450 820]);

main = uigridlayout(f,[1 2]);
main.ColumnWidth = {430,'1x'};
main.Padding = [10 10 10 10];
main.ColumnSpacing = 10;

%% ============================================================
% LEFT
% =============================================================

left = uigridlayout(main,[2 1]);
left.Layout.Row = 1;
left.Layout.Column = 1;
left.RowHeight = {'1x',105};
left.RowSpacing = 8;

%% ============================================================
% Parameter panel
% =============================================================

panel = uipanel(left,'Title','Processing');
panel.Layout.Row = 1;

g = uigridlayout(panel,[18 2]);
g.ColumnWidth = {175,'1x'};
g.RowHeight = repmat({28},1,18);
g.Padding = [8 8 8 8];
g.RowSpacing = 5;

%% Data name

makeLabel(g,'Data name',1);

eDataName = uieditfield(g,'text','Value','');
eDataName.Layout.Row = 1;
eDataName.Layout.Column = 2;

%% DataBrowser

btnGet = uibutton(g,'push','Text','Get selected DataBrowser variable');
btnGet.Layout.Row = 2;
btnGet.Layout.Column = [1 2];

%% Method

makeLabel(g,'Method',3);

eMethod = uidropdown(g,...
    'Items',{'CSAPS','Gaussian','Savitzky-Golay',...
    'Destripe subtract','Destripe divide'},...
    'Value','CSAPS');

eMethod.Layout.Row = 3;
eMethod.Layout.Column = 2;

%% CSAPS

makeLabel(g,'CSAPS smoothing',4);

eCsaps = uieditfield(g,'numeric','Value',0.999);
eCsaps.Layout.Row = 4;
eCsaps.Layout.Column = 2;

%% Gaussian X

makeLabel(g,'X smooth window',5);

eXSmooth = uieditfield(g,'numeric','Value',5);
eXSmooth.Layout.Row = 5;
eXSmooth.Layout.Column = 2;

%% Gaussian Y

makeLabel(g,'Y smooth window',6);

eYSmooth = uieditfield(g,'numeric','Value',3);
eYSmooth.Layout.Row = 6;
eYSmooth.Layout.Column = 2;

%% SG order

makeLabel(g,'SG order',7);

eSGOrder = uieditfield(g,'numeric','Value',3);
eSGOrder.Layout.Row = 7;
eSGOrder.Layout.Column = 2;

%% SG window

makeLabel(g,'SG window',8);

eSGWindow = uieditfield(g,'numeric','Value',11);
eSGWindow.Layout.Row = 8;
eSGWindow.Layout.Column = 2;

%% Stripe slow window

makeLabel(g,'Stripe slow window',9);

eStripeWindow = uieditfield(g,'numeric','Value',51);
eStripeWindow.Layout.Row = 9;
eStripeWindow.Layout.Column = 2;

%% Stripe Y smooth

makeLabel(g,'Stripe Y smooth',10);

eStripeYSmooth = uieditfield(g,'numeric','Value',15);
eStripeYSmooth.Layout.Row = 10;
eStripeYSmooth.Layout.Column = 2;

%% Stripe Y min

makeLabel(g,'Stripe Y min',11);

eStripeYMin = uieditfield(g,'text','Value','auto');
eStripeYMin.Layout.Row = 11;
eStripeYMin.Layout.Column = 2;

%% Stripe Y max

makeLabel(g,'Stripe Y max',12);

eStripeYMax = uieditfield(g,'text','Value','auto');
eStripeYMax.Layout.Row = 12;
eStripeYMax.Layout.Column = 2;

%% Derivative method

makeLabel(g,'Derivative',13);

eDerivative = uidropdown(g,...
    'Items',{'Central difference','Gradient twice'},...
    'Value','Central difference');

eDerivative.Layout.Row = 13;
eDerivative.Layout.Column = 2;

%% Display

makeLabel(g,'Display',14);

eDisplay = uidropdown(g,...
    'Items',{'Smoothed','2nd derivative'},...
    'Value','2nd derivative');

eDisplay.Layout.Row = 14;
eDisplay.Layout.Column = 2;

%% Notes

note1 = uilabel(g,'Text','Smooth windows are in data points.',...
    'FontColor',[0.4 0.4 0.4]);
note1.Layout.Row = 15;
note1.Layout.Column = [1 2];

note2 = uilabel(g,'Text','Stripe Y range: auto = use all Y.',...
    'FontColor',[0.4 0.4 0.4]);
note2.Layout.Row = 16;
note2.Layout.Column = [1 2];

note3 = uilabel(g,'Text','SG window is automatically made odd.',...
    'FontColor',[0.4 0.4 0.4]);
note3.Layout.Row = 17;
note3.Layout.Column = [1 2];

note4 = uilabel(g,'Text','Destripe is applied BEFORE smoothing.',...
    'FontWeight','bold');
note4.Layout.Row = 18;
note4.Layout.Column = [1 2];

%% ============================================================
% Buttons
% =============================================================

bottom = uigridlayout(left,[2 2]);
bottom.Layout.Row = 2;
bottom.RowHeight = {45,35};
bottom.ColumnWidth = {'1x','1x'};
bottom.ColumnSpacing = 8;

btnRun = uibutton(bottom,'push','Text','RUN SELECTED',...
    'FontWeight','bold','FontSize',14);
btnRun.Layout.Row = 1;
btnRun.Layout.Column = 1;

btnAll = uibutton(bottom,'push','Text','RUN ALL',...
    'FontWeight','bold','FontSize',14);
btnAll.Layout.Row = 1;
btnAll.Layout.Column = 2;

status = uilabel(bottom,'Text','Ready','HorizontalAlignment','center');
status.Layout.Row = 2;
status.Layout.Column = [1 2];

%% ============================================================
% RIGHT
% =============================================================

right = uigridlayout(main,[2 2]);
right.Layout.Row = 1;
right.Layout.Column = 2;
right.RowHeight = {'1x','1x'};
right.ColumnWidth = {'1x','1x'};
right.RowSpacing = 8;
right.ColumnSpacing = 8;

axOriginal = uiaxes(right);
axOriginal.Layout.Row = 1;
axOriginal.Layout.Column = 1;
title(axOriginal,'Original');

axProcessed = uiaxes(right);
axProcessed.Layout.Row = 1;
axProcessed.Layout.Column = 2;
title(axProcessed,'Processed');

axDerivative = uiaxes(right);
axDerivative.Layout.Row = 2;
axDerivative.Layout.Column = 1;
title(axDerivative,'2nd derivative along x');

axStripe = uiaxes(right);
axStripe.Layout.Row = 2;
axStripe.Layout.Column = 2;
title(axStripe,'Estimated stripe profile');

%% ============================================================
% App
% =============================================================

app = struct();
app.Figure = f;
app.LastSmooth = [];
app.LastDerivative = [];
app.LastStripe = [];
app.LastMethod = '';

%% ============================================================
% Callbacks
% =============================================================

btnGet.ButtonPushedFcn = @(~,~)getDataBrowserName();
btnRun.ButtonPushedFcn = @(~,~)runSelected();
btnAll.ButtonPushedFcn = @(~,~)runAll();

%% ============================================================
% Helper
% =============================================================

    function makeLabel(parent,txt,row)
        h = uilabel(parent,'Text',txt);
        h.Layout.Row = row;
        h.Layout.Column = 1;
    end

%% ============================================================
% Get selected DataBrowser variable
% =============================================================

    function getDataBrowserName()
        try
            h1 = findobj('Tag','DataBrowser');

            if isempty(h1)
                error('DataBrowser not found.');
            end

            h1 = guidata(h1(1));

            if ~isfield(h1,'VarNames') || isempty(h1.VarNames)
                error('No variable selected in DataBrowser.');
            end

            eDataName.Value = h1.VarNames{1};
            status.Text = ['Selected: ' eDataName.Value];

        catch ME
            uialert(f,ME.message,'DataBrowser');
        end
    end

%% ============================================================
% Read data
% =============================================================

    function [data,dataName] = getData()
        dataName = strtrim(eDataName.Value);

        if isempty(dataName)
            error('Enter a data variable name or select one from DataBrowser.');
        end

        existsFlag = evalin('base',...
            sprintf('exist(''%s'',''var'')',dataName));

        if existsFlag~=1
            error('Variable "%s" does not exist in base workspace.',dataName);
        end

        data = evalin('base',dataName);

        if ~isfield(data,'x') || ~isfield(data,'y') || ~isfield(data,'value')
            error('Data must contain .x, .y and .value.');
        end
    end

%% ============================================================
% Run selected
% =============================================================

    function runSelected()
        status.Text = 'Running...';
        drawnow;

        try
            [data,dataName] = getData();
            method = eMethod.Value;

            [smoothData,d2Data,stripe] = processData(data,method);

            app.LastSmooth = smoothData;
            app.LastDerivative = d2Data;
            app.LastStripe = stripe;
            app.LastMethod = method;

            suffix = methodSuffix(method);

            smoothName = matlab.lang.makeValidName(...
                [dataName '_' suffix '_smooth']);

            d2Name = matlab.lang.makeValidName(...
                [dataName '_' suffix '_d2x']);

            assignin('base',smoothName,smoothData);
            assignin('base',d2Name,d2Data);

            updatePlots(data,smoothData,d2Data,stripe,method);

            status.Text = sprintf('Done: %s, %s',smoothName,d2Name);

        catch ME
            status.Text = ['Error: ' ME.message];
            uialert(f,ME.message,'Processing failed');
        end
    end

%% ============================================================
% Run all
% =============================================================

    function runAll()
        status.Text = 'Running all methods...';
        drawnow;

        try
            [data,dataName] = getData();

            methods = {'CSAPS','Gaussian','Savitzky-Golay',...
                'Destripe subtract','Destripe divide'};

            allResults = struct();

            for ii = 1:numel(methods)
                method = methods{ii};

                [smoothData,d2Data,stripe] = processData(data,method);

                suffix = methodSuffix(method);

                smoothName = matlab.lang.makeValidName(...
                    [dataName '_' suffix '_smooth']);

                d2Name = matlab.lang.makeValidName(...
                    [dataName '_' suffix '_d2x']);

                assignin('base',smoothName,smoothData);
                assignin('base',d2Name,d2Data);

                allResults.(suffix).smooth = smoothData;
                allResults.(suffix).d2x = d2Data;
                allResults.(suffix).stripe = stripe;
            end

            resultName = matlab.lang.makeValidName(...
                [dataName '_smoothDerivativeResults']);

            assignin('base',resultName,allResults);

            status.Text = ['Done. All methods exported: ' resultName];

        catch ME
            status.Text = ['Error: ' ME.message];
            uialert(f,ME.message,'Processing failed');
        end
    end

%% ============================================================
% Main processing
% =============================================================

    function [smoothData,d2Data,stripe] = processData(data,method)

        x = data.x(:);
        y = data.y(:);
        M = double(data.value);

        transposeBack = false;

        if size(M,1)==numel(x) && size(M,2)==numel(y)
            % Correct orientation.

        elseif size(M,2)==numel(x) && size(M,1)==numel(y)
            M = M.';
            transposeBack = true;

        else
            error('size(data.value) does not match data.x/data.y.');
        end

        Mwork = fillMissing2D(M);
        stripe = [];

        switch method

            case 'CSAPS'
                pSmooth = min(max(eCsaps.Value,0),1);
                xy = {x,y};

                % Same basic approach as your original method:
                % data.value = csaps(xy,data.value,p,xy)
                Mprocessed = csaps(xy,Mwork,pSmooth,xy);

            case 'Gaussian'
                Mprocessed = gaussianSmooth2D(...
                    Mwork,eXSmooth.Value,eYSmooth.Value);

            case 'Savitzky-Golay'
                Mprocessed = Mwork;

                wy = max(1,round(eYSmooth.Value));
                if wy>1
                    Mprocessed = smoothdata(...
                        Mprocessed,2,'gaussian',wy);
                end

                sgOrder = max(1,round(eSGOrder.Value));
                sgWindow = max(sgOrder+2,round(eSGWindow.Value));

                if mod(sgWindow,2)==0
                    sgWindow = sgWindow+1;
                end

                if sgWindow>size(Mprocessed,1)
                    sgWindow = size(Mprocessed,1);

                    if mod(sgWindow,2)==0
                        sgWindow = sgWindow-1;
                    end
                end

                if sgWindow<3
                    error('Not enough x points for Savitzky-Golay.');
                end

                if sgOrder>=sgWindow
                    sgOrder = sgWindow-1;
                end

                Mprocessed = sgolayfilt(...
                    Mprocessed,sgOrder,sgWindow,[],1);

            case 'Destripe subtract'
                [Mdestripe,stripe] = destripeSubtract(Mwork,y);

                Mprocessed = gaussianSmooth2D(...
                    Mdestripe,eXSmooth.Value,eYSmooth.Value);

            case 'Destripe divide'
                [Mdestripe,stripe] = destripeDivide(Mwork,y);

                Mprocessed = gaussianSmooth2D(...
                    Mdestripe,eXSmooth.Value,eYSmooth.Value);

            otherwise
                error('Unknown processing method.');
        end

        switch eDerivative.Value

            case 'Central difference'
                d2 = secondDerivativeCentral(Mprocessed,x);

            case 'Gradient twice'
                d2 = secondDerivativeGradient(Mprocessed,x);
        end

        smoothData = data;
        d2Data = data;

        if transposeBack
            smoothData.value = Mprocessed.';
            d2Data.value = d2.';
        else
            smoothData.value = Mprocessed;
            d2Data.value = d2;
        end
    end

%% ============================================================
% Gaussian smoothing
% =============================================================

    function Mout = gaussianSmooth2D(Min,wx,wy)
        Mout = Min;

        wx = max(1,round(wx));
        wy = max(1,round(wy));

        if wx>1
            Mout = smoothdata(Mout,1,'gaussian',wx);
        end

        if wy>1
            Mout = smoothdata(Mout,2,'gaussian',wy);
        end
    end

%% ============================================================
% Destripe subtraction
% =============================================================

    function [Mout,stripeFast] = destripeSubtract(Min,yAxis)

        idxY = stripeYIndices(yAxis);

        % Median intensity as a function of x.
        profile = median(Min(:,idxY),2,'omitnan');

        window = validOddWindow(eStripeWindow.Value,size(Min,1));

        % Slowly varying physical background.
        slow = smoothdata(profile,'sgolay',window);

        % Fast x-dependent component is regarded as stripe.
        stripeFast = profile-slow;

        % Subtract the same stripe from every y.
        Mout = Min-stripeFast;
    end

%% ============================================================
% Destripe division / detector gain correction
% =============================================================

    function [Mout,gain] = destripeDivide(Min,yAxis)

        idxY = stripeYIndices(yAxis);
        Mtmp = Min;

        wy = max(1,round(eStripeYSmooth.Value));

        if wy>1
            Mtmp = smoothdata(Mtmp,2,'gaussian',wy);
        end

        profile = median(Mtmp(:,idxY),2,'omitnan');

        window = validOddWindow(eStripeWindow.Value,size(Min,1));
        slow = smoothdata(profile,'sgolay',window);

        gain = profile./slow;

        bad = ~isfinite(gain) | abs(gain)<eps;
        gain(bad) = 1;

        Mout = Min./gain;
    end

%% ============================================================
% Valid odd window
% =============================================================

    function window = validOddWindow(requested,nPoints)

        window = max(3,round(requested));

        if mod(window,2)==0
            window = window+1;
        end

        if window>nPoints
            window = nPoints;

            if mod(window,2)==0
                window = window-1;
            end
        end

        if window<3
            error('Not enough points for stripe smoothing.');
        end
    end

%% ============================================================
% Stripe Y range
% =============================================================

    function idx = stripeYIndices(yAxis)

        yminText = strtrim(eStripeYMin.Value);
        ymaxText = strtrim(eStripeYMax.Value);

        if strcmpi(yminText,'auto') || strcmpi(ymaxText,'auto')
            idx = 1:numel(yAxis);
            return
        end

        ymin = str2double(yminText);
        ymax = str2double(ymaxText);

        if isnan(ymin) || isnan(ymax)
            error('Stripe Y min/max must be numbers or "auto".');
        end

        yrange = sort([ymin ymax]);

        idx = find(yAxis>=yrange(1) & yAxis<=yrange(2));

        if isempty(idx)
            error('Selected stripe Y range contains no data points.');
        end
    end

%% ============================================================
% Central second derivative
% =============================================================

    function fxx = secondDerivativeCentral(f0,x)

        x = x(:);

        if numel(x)<3
            error('At least 3 x points are required.');
        end

        dx = diff(x);
        dxMean = mean(dx);

        % Central difference assumes approximately uniform x.
        relativeNonuniformity = max(abs(dx-dxMean))/max(abs(dxMean),eps);

        if relativeNonuniformity>1e-4
            error(['x is not uniformly spaced. Use "Gradient twice" ',...
                'for this dataset.']);
        end

        d2f = diff(f0,2,1);

        fxx = zeros(size(f0),'like',f0);
        fxx(2:end-1,:) = d2f/(dxMean^2);

        % Copy nearest calculated derivative to boundaries.
        fxx(1,:) = fxx(2,:);
        fxx(end,:) = fxx(end-1,:);
    end

%% ============================================================
% Gradient twice
% =============================================================

    function fxx = secondDerivativeGradient(f0,x)

        x = x(:);

        fxx = zeros(size(f0),'like',f0);

        for jj = 1:size(f0,2)
            firstDerivative = gradient(f0(:,jj),x);
            fxx(:,jj) = gradient(firstDerivative,x);
        end

        if numel(x)>=2
            fxx(1,:) = fxx(2,:);
            fxx(end,:) = fxx(end-1,:);
        end
    end

%% ============================================================
% Fill missing data
% =============================================================

    function M = fillMissing2D(M)

        M = fillmissing(M,'linear',1,'EndValues','nearest');
        M = fillmissing(M,'linear',2,'EndValues','nearest');
        M(~isfinite(M)) = 0;
    end

%% ============================================================
% Method suffix
% =============================================================

    function s = methodSuffix(method)

        switch method
            case 'CSAPS'
                s = 'csaps';

            case 'Gaussian'
                s = 'gaussian';

            case 'Savitzky-Golay'
                s = 'sgolay';

            case 'Destripe subtract'
                s = 'destripeSubtract';

            case 'Destripe divide'
                s = 'destripeDivide';

            otherwise
                s = 'processed';
        end
    end

%% ============================================================
% Update plots
% =============================================================

    function updatePlots(original,smoothData,d2Data,stripe,method)

        plotMap(axOriginal,original,'Original');
        plotMap(axProcessed,smoothData,[method ' processed']);
        plotMap(axDerivative,d2Data,[method ' : d^2I/dx^2']);

        cla(axStripe);

        if ~isempty(stripe)
            plot(axStripe,original.x(:),stripe,'-');
            xlabel(axStripe,'x');
            ylabel(axStripe,'Stripe / gain');
            title(axStripe,'Estimated x stripe');
            grid(axStripe,'on');
        else
            text(axStripe,0.5,0.5,'No destriping in this method',...
                'Units','normalized','HorizontalAlignment','center');

            axStripe.XTick = [];
            axStripe.YTick = [];
        end
    end

%% ============================================================
% Plot 2D map
% =============================================================

    function plotMap(ax,D,plotTitle)

        xx = D.x(:);
        yy = D.y(:);
        Vplot = D.value;

        if isequal(size(Vplot),[numel(xx),numel(yy)])
            Vplot = Vplot.';
        elseif isequal(size(Vplot),[numel(yy),numel(xx)])
            % Already suitable for imagesc.
        else
            error('Data dimensions do not match x/y.');
        end

        imagesc(ax,xx,yy,Vplot);
        axis(ax,'xy');
        colorbar(ax);

        xlabel(ax,'x');
        ylabel(ax,'y');
        title(ax,plotTitle);
    end

end