%% from a map
% take MDC and plot; along the other direciton as that of before
h1=findobj('Tag','DataBrowser');
h1=guidata(h1(1));
handles.VarName=h1.VarNames{1};
data = evalin('base',handles.VarName);
z00 = [-0.007,-0.006]; % in eV: the range and step of MDC
figure;
hold on;
[~,zn1] = min(abs(data.z-z00(1)));
[~,zn2] = min(abs(data.z-z00(2)));

% smooth color evolution: deep red -> light yellow
base = [
    0.25 0.00 0.00   % deep dark red
    0.55 0.00 0.00   % dark red
    0.85 0.10 0.05   % red
    0.95 0.45 0.10   % orange
    0.95 0.70 0.18   % dark yellow-orange
    0.92 0.82 0.40   % muted warm yellow
];
n = length(data.x);
if n == 1
    colorlist = base(end,:);
else
    colorlist = interp1( ...
        linspace(0,1,size(base,1)), ...
        base, ...
        linspace(0,1,n));
end
% reorder colors according to sorted x
[B,I] = sort(data.x);
[B,Ip] = sort(I);
colorlist = colorlist(Ip,:);

for i=1:length(data.x)
    x = data.y;
    x = x - 0.00;
        if i==1
            x=x+0.00;
        end
        if i==2
            x=x+0.0;
        end
        if i==5
            x=x+0.00;
        end
%         if i >= 4 && i <6
%             x=x-0.01;
%         end
%         if i == 6
%             x=x-0.003;
%         end
%         if i == 7
%             x=x-0.008;
%         end
%         if i == 8
%             x=x-0.003;
%         end
%         if i == 15
%             x=x+0.008;
%         end
    y = sum(data.value(i,:,zn1:zn2),3);
    if i==1
        y0=max(y);
    end
    offset = 0.5*y0*i;
%     offset=0;
    strr = append('x=',string(data.x(i)),',y=',string(mean(z00)));
    plot(x,y+offset,'DisplayName',strr,'color',colorlist(i,:));
    hold on
end
legend

%% publication-style 3D waterfall MDC plot
%% 3D waterfall of MDCs, mark multiple k positions, and connect them

h1 = findobj('Tag','DataBrowser');
h1 = guidata(h1(1));
handles.VarName = h1.VarNames{1};
data = evalin('base',handles.VarName);
data.value = double(data.value);

% energy window to integrate
% z00 = [-0.0012, 0]; % for USb2 aging
z00 = [-0.0015, 0]; % for USb2 dosing
[~, zn1] = min(abs(data.z - z00(1)));
[~, zn2] = min(abs(data.z - z00(2)));
if zn1 > zn2
    tmp = zn1; zn1 = zn2; zn2 = tmp;
end

% k positions to track
% kList = [ -0.398,-0.288, -0.273,-0.196]; % for USb2 aging
kList = [ -0.398,-0.288, -0.273,-0.196]; % for USb2 dosing
knorm = -0.273;

% sort x for clean ordering
[xSorted, idxSort] = sort(data.x);

% waterfall colors
co = get(groot,'defaultAxesColorOrder');
colorlist = co(mod(0:numel(xSorted)-1, size(co,1)) + 1, :);

% colors for tracked k lines
trackColors = lines(numel(kList));

figure('Color','w');
hold on
grid on
box on
view(3)

% store tracked intensities
ptZ = nan(numel(kList), numel(xSorted));

for ii = 1:numel(xSorted)

    ix = idxSort(ii);
    x = data.y;
%     x = x - 0.002;
%     if ix==1
%         x=x+0.005;
%     end
%     if ix==2
%         x=x+0.0;
%     end
%     if ix==5
%         x=x+0.00;
%     end
    [~, knormn] = min(abs(x - knorm));
    % integrate over energy window -> one MDC
    mdc = sum(data.value(ix,:,zn1:zn2), 3);
    mdc = squeeze(mdc);
%     mdc = mdc/mdc(knormn);
%     mdc = mdc/max(mdc);

    % plot waterfall curve
    plot3(x, ...
          xSorted(ii) * ones(size(data.y)), ...
          mdc, ...
          'Color', colorlist(ii,:), ...
          'LineWidth', 1.4);

    % take points at all k positions
    for ik = 1:numel(kList)

        k0 = kList(ik);

        % interpolate intensity at this k
        ptZ(ik, ii) = interp1(x, mdc, k0, 'linear', NaN);

        % mark point
        if isfinite(ptZ(ik, ii))

            plot3(k0, ...
                  xSorted(ii), ...
                  ptZ(ik, ii), ...
                  'p', ...
                  'MarkerSize', 3, ...
                  'MarkerFaceColor', trackColors(ik,:), ...
                  'MarkerEdgeColor', 'k');

        end
    end
end

% connect each tracked-k line
for ik = 1:numel(kList)

    valid = isfinite(ptZ(ik,:));

    plot3(kList(ik) * ones(1,sum(valid)), ...
          xSorted(valid), ...
          ptZ(ik,valid), ...
          '--', ...
          'Color', trackColors(ik,:), ...
          'LineWidth', 1.8);

    % label at end
    lastValid = find(valid, 1, 'last');

    if ~isempty(lastValid)

        text(kList(ik), ...
             xSorted(lastValid), ...
             ptZ(ik,lastValid), ...
             sprintf('  k = %.3f', kList(ik)), ...
             'Color', trackColors(ik,:), ...
             'FontName', 'Arial', ...
             'FontSize', 10, ...
             'FontWeight', 'bold');

    end
end

xlabel('k');
ylabel('x');
zlabel('Integrated intensity');
title(sprintf('MDC waterfall integrated over E = [%.4f, %.4f] eV', ...
      z00(1), z00(2)));
set(gca, ...
    'FontName','Arial', ...
    'FontSize',11, ...
    'LineWidth',1, ...
    'TickDir','out', ...
    'Box','off');
daspect([0.4,1.5,1.5])

%% take EDC and plot from map
h1=findobj('Tag','DataBrowser');
h1=guidata(h1(1));
handles.VarName=h1.VarNames{1};
data = evalin('base',handles.VarName);
erangefornormalization = [-0.08,-0.05];
y0 = -0.02;y1 = 0.02;% in angle: the range of EDC
[~,yn1] = min(abs(data.y-y0));
[~,yn2] = min(abs(data.y-y1));
y0a = 0;y1a =18;% in angle: the 2nd range of EDC
[~,yn1a] = min(abs(data.y-y0a));
[~,yn2a] = min(abs(data.y-y1a));
z = data.z;
[~,zn1] = min(abs(data.z-erangefornormalization(1)));
[~,zn2] = min(abs(data.z-erangefornormalization(2)));
xlist = [1:length(data.x)];
figure
hold on;
colorlist = turbo(length(xlist));
for i = 1:length(xlist)
    % x = sum(data.value(xlist(i),[yn1:yn2,yn1a:yn2a],:),2);
    x = sum(data.value(xlist(i),[yn1:yn2],:),2);
    x = reshape(x,1,[]);
    x = x./sum(x(zn1:zn2));
    offset = -0.00*max(x)*i;
    strr = append('x=',string(data.x(xlist(i))),'K');
    plot(z,x+offset,'DisplayName',strr,'color',colorlist(i,:));
end
legend
title('y='+string(y0)+'~'+string(y1))
% view(90,-90)
% formatting
a=findobj(gcf); % get the handles associated with the current figure
allaxes=findall(a,'Type','axes'); set(allaxes,'FontName','Cambria Math','FontWeight','Bold','FontSize',11);
ax = gca;
ax.TickLength = [0.02 0.04];
ax.LineWidth = 1;
ax.Layer = 'top';
box on
xlabel('\it{E}\rm - \it{E}\rm_F (eV)','Interpreter','tex')
ylabel('Intensity (a.u.)'); 
a=findobj(gcf); % get the handles associated with the current figure
alllines=findall(a,'Type','line');
set(alllines,'Linewidth',1);

%% 3D waterfall of EDCs from selected k range, mark multiple energy positions, and connect them

h1 = findobj('Tag','DataBrowser');
h1 = guidata(h1(1));
handles.VarName = h1.VarNames{1};
data = evalin('base',handles.VarName);
data.value = double(data.value);

% ----- choose k range for EDC integration -----
k00 = [-18,19];   % change as needed
[~, kn1] = min(abs(data.y - k00(1)));
[~, kn2] = min(abs(data.y - k00(2)));
if kn1 > kn2
    tmp = kn1; kn1 = kn2; kn2 = tmp;
end

% ----- energy positions to track -----
EList = [-33.08,-32.66,-31.84,-31.44,-31.088,-30.735];   % modify as needed

% sort x for clean waterfall order
[xSorted, idxSort] = sort(data.x);

% MATLAB default plot colors for waterfall curves
co = get(groot,'defaultAxesColorOrder');
colorlist = co(mod(0:numel(xSorted)-1, size(co,1)) + 1, :);

% colors for tracked energy lines
trackColors = lines(numel(EList));

figure('Color','w');
hold on
grid on
box on
view(3)

% store tracked intensities:
% ptZ(ie, ix) = intensity at EList(ie) for xSorted(ix)
ptZ = nan(numel(EList), numel(xSorted));

for ii = 1:numel(xSorted)

    ix = idxSort(ii);

    % integrate over k window -> one EDC
    edc = sum(data.value(ix, kn1:kn2, :), 2);
    edc = squeeze(edc);   % size: [numel(z), 1]
    edc = edc/max(edc);

    % plot EDC as a 3D waterfall curve
    % x-axis: energy (data.z)
    % y-axis: x position
    % z-axis: intensity
    plot3(data.z, ...
          xSorted(ii) * ones(size(data.z)), ...
          edc, ...
          'Color', colorlist(ii,:), ...
          'LineWidth', 1.4);

    % take points at all specified energies
    for ie = 1:numel(EList)

        E0 = EList(ie);

        % interpolate intensity at this energy
        ptZ(ie, ii) = interp1(data.z, edc, E0, 'linear', NaN);

        % mark point
        if isfinite(ptZ(ie, ii))
            plot3(E0, ...
                  xSorted(ii), ...
                  ptZ(ie, ii), ...
                  'o', ...
                  'MarkerSize', 3, ...
                  'MarkerFaceColor', trackColors(ie,:), ...
                  'MarkerEdgeColor', 'k');
        end
    end
end

% connect each tracked-energy line
for ie = 1:numel(EList)

    valid = isfinite(ptZ(ie,:));

    plot3(EList(ie) * ones(1, sum(valid)), ...
          xSorted(valid), ...
          ptZ(ie, valid), ...
          '--', ...
          'Color', trackColors(ie,:), ...
          'LineWidth', 1.8);

    % label at end
    lastValid = find(valid, 1, 'last');
    if ~isempty(lastValid)
        text(EList(ie), ...
             xSorted(lastValid), ...
             ptZ(ie, lastValid), ...
             sprintf('  E = %.3f', EList(ie)), ...
             'Color', trackColors(ie,:), ...
             'FontName', 'Arial', ...
             'FontSize', 10, ...
             'FontWeight', 'bold');
    end
end

xlabel('Energy');
ylabel('x');
zlabel('Integrated intensity');

title(sprintf('EDC waterfall integrated over k = [%.4f, %.4f]', k00(1), k00(2)));

set(gca, ...
    'FontName','Arial', ...
    'FontSize',11, ...
    'LineWidth',1, ...
    'TickDir','out', ...
    'Box','off');
%% from a map
% take MDC and plot;
data_str = 'Map'; % insert file name
data = evalin('base',data_str);
z00 = [40.5,40.52]; % in eV: the range and step of MDC
% figure;
hold on;
y00 = 1390;
[~,yn0] = min(abs(data.y-y00));
[~,zn1] = min(abs(data.z-z00(1)));
[~,zn2] = min(abs(data.z-z00(2)));
for i=0:length(yn0)-1
    i = i+1;
    x = data.x;
    y = sum(data.value(:,yn0,zn1:zn2),3);
    if i==1
        meanofy = mean(y);
    end
    offset = y00;
    plot(x,y./max(y)*20+offset,'Color','r'); 
    plot(x(1:end-1)+1/2*(x(2)-x(1)),+diff(y)/max(-diff(y))*20+offset,'Color','b')
%     plot(x,y+offset,'Color','r'); % plot integrated and smoothed data
    hold on
    % find the highest peak position
%     y2 = smooth(x,y,0.1,'rloess');
%     plot(x,y2+offset,'Color','r'); 
%     [mx,ind]=maxk(y2,3);
%     secondMax=mx(2);
%     index=ind(2);
%     xm = data.x(find(y==max(y)));
%     text(x(ind(1)),mx(1)+offset,'|')
%     text(x(ind(2)),mx(2)+offset,'|')
%     line([-1.5,1.5],offset+[mean(y),mean(y)],'Color','r','LineStyle','-')
end
hold off


%% MDC: Donot need to be a map; select in data_broswer
h1=findobj('Tag','DataBrowser');
h1=guidata(h1(1));
y00 = [-0.004,-0.00];
figure;
hold on;
for i = 1:size(h1.VarNames,2)
    handles.VarName=h1.VarNames{i};
    data = evalin('base',handles.VarName);
    [~,yn1] = min(abs(data.y-y00(1)));
    [~,yn2] = min(abs(data.y-y00(2)));
    x = data.x(5:end-5);
    y = sum(data.value(5:end-5,yn1:yn1+5),2);
    if i==1
        meanofy = mean(y);
    end
    offset = -(i-1)*meanofy;
    plot(x,y+offset); 
    hold on
%     plot(-x,y+offset);
end
hold off
% xlim([-0.6,0.6])