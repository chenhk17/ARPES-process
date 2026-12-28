
%% Take EDC / MDC from a 3D map
% data.x: temperature / dosing / aging / kx
% data.y: momentum / angle
% data.z: energy
% data.value: intensity [nx, ny, nz]

%% ==================== User parameters ====================

dataname = 'your_data';

cutType = 'MDC';             % 'MDC' or 'EDC'
plotType = '3D';              % '2D' or '3D'

energyRange = [-0.0015,0];    % Energy integration range for MDC
momentumRange = [-0.02,0.02]; % Momentum integration range for EDC

normalization = 'none';      % 'none', 'max', 'range', 'point'
normRange = [-0.08,-0.05];    % Normalization range
normPoint = -0.273;          % Normalization at a fixed k or E

offsetFactor = 0.5;          % Vertical offset for 2D plot
colorMode = 'default';       % 'default', 'turbo', 'warm'
lineWidth = 1.4;

trackPositions = [-0.398,-0.288,-0.273,-0.196]; % k or E positions
% trackPositions = [];       % Disable tracking

%% ==================== Load data ====================

data = evalin('base',dataname);
data.value = double(data.value);

[xSorted,idxSort] = sort(data.x(:));
n = numel(xSorted);

%% ==================== Extract EDC / MDC ====================

switch upper(cutType)

    case 'MDC'

        cutAxis = data.y(:);
        integrationRange = energyRange;

        [~,i1] = min(abs(data.z-energyRange(1)));
        [~,i2] = min(abs(data.z-energyRange(2)));
        ids = min(i1,i2):max(i1,i2);

        curves = reshape(sum(data.value(idxSort,:,ids),3),n,[]);

        xLabelText = 'Momentum';
        titleText = sprintf('MDC integrated over E = [%.4g, %.4g] eV',integrationRange);

    case 'EDC'

        cutAxis = data.z(:);
        integrationRange = momentumRange;

        [~,i1] = min(abs(data.y-momentumRange(1)));
        [~,i2] = min(abs(data.y-momentumRange(2)));
        ids = min(i1,i2):max(i1,i2);

        curves = reshape(sum(data.value(idxSort,ids,:),2),n,[]);

        xLabelText = 'Energy (eV)';
        titleText = sprintf('EDC integrated over k = [%.4g, %.4g]',integrationRange);

    otherwise

        error('cutType must be MDC or EDC.');

end

%% ==================== Normalization ====================

switch lower(normalization)

    case 'none'

        % Keep original integrated intensity.

    case 'max'

        curves = curves./max(curves,[],2);

    case 'range'

        [~,i1] = min(abs(cutAxis-normRange(1)));
        [~,i2] = min(abs(cutAxis-normRange(2)));
        ids = min(i1,i2):max(i1,i2);

        curves = curves./sum(curves(:,ids),2);

    case 'point'

        [~,idx] = min(abs(cutAxis-normPoint));
        curves = curves./curves(:,idx);

    otherwise

        error('Unknown normalization mode.');

end

%% ==================== Colors ====================

switch lower(colorMode)

    case 'default'

        co = get(groot,'defaultAxesColorOrder');
        colorlist = co(mod(0:n-1,size(co,1))+1,:);

    case 'turbo'

        colorlist = turbo(n);

    case 'warm'

        base = [
            0.25 0.00 0.00
            0.55 0.00 0.00
            0.85 0.10 0.05
            0.95 0.45 0.10
            0.95 0.70 0.18
            0.92 0.82 0.40
        ];

        colorlist = interp1(linspace(0,1,size(base,1)),base,linspace(0,1,n));

    otherwise

        error('Unknown color mode.');

end

%% ==================== Plot ====================

figure('Color','w');
hold on;

switch upper(plotType)

    %% 2D stacked plot

    case '2D'

        y0 = max(curves(1,:));

        for i = 1:n

            offset = offsetFactor*y0*(i-1);

            plot(cutAxis,curves(i,:)+offset,'Color',colorlist(i,:),'LineWidth',lineWidth,'DisplayName',sprintf('x = %.6g',xSorted(i)));

        end

        xlabel(xLabelText);

        if strcmpi(normalization,'none')
            ylabel('Integrated intensity (a.u.)');
        else
            ylabel('Normalized intensity (a.u.)');
        end

        legend('Location','best');

    %% 3D waterfall plot

    case '3D'

        view(3);
        grid on;

        for i = 1:n

            plot3(cutAxis,xSorted(i)*ones(size(cutAxis)),curves(i,:),'Color',colorlist(i,:),'LineWidth',lineWidth);

        end

        xlabel(xLabelText);
        ylabel('x');

        if strcmpi(normalization,'none')
            zlabel('Integrated intensity');
        else
            zlabel('Normalized intensity');
        end

    otherwise

        error('plotType must be 2D or 3D.');

end

%% ==================== Track fixed k / E positions ====================

ptZ = nan(numel(trackPositions),n);
trackColors = lines(numel(trackPositions));

for j = 1:numel(trackPositions)

    p = trackPositions(j);

    % Interpolate intensity at the selected position.
    ptZ(j,:) = interp1(cutAxis,curves.',p,'linear',NaN);

    valid = isfinite(ptZ(j,:));

    if strcmpi(plotType,'3D') && any(valid)

        % Mark and connect tracked positions.
        plot3(p*ones(1,nnz(valid)),xSorted(valid),ptZ(j,valid),'o--','Color',trackColors(j,:),'LineWidth',1.8,'MarkerSize',4,'MarkerFaceColor',trackColors(j,:),'MarkerEdgeColor','k');

        % Label at the last valid point.
        last = find(valid,1,'last');

        if strcmpi(cutType,'MDC')
            labelText = sprintf('  k = %.3f',p);
        else
            labelText = sprintf('  E = %.3f',p);
        end

        text(p,xSorted(last),ptZ(j,last),labelText,'Color',trackColors(j,:),'FontSize',10,'FontWeight','bold');

    end

end

%% ==================== Figure formatting ====================

title(titleText);

set(gca,'FontName','Arial','FontSize',11,'LineWidth',1,'TickDir','out','Layer','top');

box on;
hold off;
