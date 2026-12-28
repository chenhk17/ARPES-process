%% Take EDC and plot
dataname = 'your_data';
data = evalin('base',dataname);

x00 = -2:2:14;              % momentum/angle center positions
y00 = [2.62,2.65];          % Energy range for normalization / intensity
colorcode = 'b';
x_integration_range = 2;    % Total integration width
normalization = 0;
symmetrization = 0;
dividefactor = 1;

x = data.y(:);
data.value(isnan(data.value)) = 0;
idxE = x >= min(y00) & x <= max(y00);

figure; hold on;
for x0 = x00
    idxX = abs(data.x-x0) <= x_integration_range/2;
    y = mean(data.value(idxX,:),1)'/dividefactor;
    meanofregion = mean(y(idxE));

    if normalization
        plot(x,y/meanofregion+x0,'Color',colorcode);
    elseif symmetrization
        xmax = min(max(x),-min(x));
        idx = abs(x) <= xmax;
        x_sym = x(idx);
        y_sym = (y(idx)+interp1(x,y,-x_sym,'linear'))/2;
        plot(x_sym,y_sym+x0,'Color',colorcode);
    else
        plot(x,y+x0,'Color',colorcode);
        text(y00(1),meanofregion*1.3+x0,string(meanofregion),'Color',colorcode);
    end
end
hold off;



%% Take MDC and plot
dataname = 'your_data';
data = evalin('base',dataname);

y00 = -0.002:0.001:-0.002;   % Energy center energies
nIntegration = 30;          % Number of additional energy points
amplitude = 0.008;
colorcode = 'k';

figure; hold on;
for y0 = y00
    [~,yn] = min(abs(data.y-y0));
    x = data.x(:);
    y = sum(data.value(:,yn:min(yn+nIntegration,end)),2);

    idx = isfinite(y);
    x = x(idx);
    y = y(idx);
    y = y-min(y);

    patch([x;NaN],[y/max(y)*amplitude+y0;NaN],colorcode,...
        'EdgeColor',colorcode,'LineWidth',1.5,'EdgeAlpha',0.2,'FaceColor','none');
end
hold off;


%% Normalize
%% Obtain Au MDC intensity profile
dataname = 'your_Au_data';
data = evalin('base',dataname);

y0 = 2.62;
y1 = 2.68;
smoothfactor = 0.2;

idxE = data.y >= y0 & data.y <= y1;
x = data.x(:);
y = mean(data.value(:,idxE),2);
y = y/max(y);
yy = smoothdata(y,'SmoothingFactor',smoothfactor);

figure;
plot(x,y); hold on;
plot(x,yy); hold off;

MCP_inhomo = y./yy;

%% Normalize target data with Au intensity profile
dataname = 'your_sample_data';
data = evalin('base',dataname);

X = data;
X.value = data.value./yy(:);

assignin('base',[dataname '_norm'],X);

