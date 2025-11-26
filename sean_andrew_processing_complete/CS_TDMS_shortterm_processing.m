% === Read TDMS (older MATLAB: one output) ===
raw = tdmsread('F:\GaN_2.tdms');   % returns a cell array; may include tables/timetables

ch = cell(size(raw));
names = {};   % channel names here

for k = 1:numel(raw)
    c = raw{k};

    % unwrap single nested cells
    while iscell(c) && numel(c) == 1
        c = c{1};
    end

    if istimetable(c)
        y = c.Variables;
        varNames = c.Properties.VariableNames;   %get names
    elseif istable(c)
        y = table2array(c);
        varNames = c.Properties.VariableNames;   % get names
    elseif isnumeric(c)
        y = c;
        % synthetic names: Ch1, Ch2, ...
        varNames = arrayfun(@(i) sprintf('Ch%d',i), 1:size(y,2), 'UniformOutput', false);
    elseif iscell(c)
        flat = c;
        while iscell(flat) && ~isempty(flat)
            flat = flat{1};
        end
        if istimetable(flat), y = flat.Variables; varNames = flat.Properties.VariableNames;
        elseif istable(flat), y = table2array(flat); varNames = flat.Properties.VariableNames;
        elseif isnumeric(flat), y = flat;
            varNames = arrayfun(@(i) sprintf('Ch%d',i), 1:size(y,2), 'UniformOutput', false);
        else
            error('Unsupported element type at channel %d: %s', k, class(flat));
        end
    else
        error('Unsupported element type at channel %d: %s', k, class(c));
    end

    % column ensure
    if isvector(y)
        y = y(:);
    end

    ch{k} = y;
    names = [names, varNames];   % collect names
end

% === Drop empties and equalize length ===
isGood = cellfun(@(y) ~isempty(y) && size(y,1)>0, ch);
ch = ch(isGood);

Lrows = cellfun(@(y) size(y,1), ch);
N = min(Lrows);

ch = cellfun(@(y) y(1:N,:), ch, 'UniformOutput', false);

% === Stack into one numeric matrix ===
% === Stack into one numeric matrix ===
dataMat = [];
for k = 1:numel(ch)
    dataMat = [dataMat, ch{k}];
end

names = names(1:size(dataMat,2));

%  SCALE THE CHANNELS
scaleFactors = [257, 3.7, 10];   
if numel(scaleFactors) < size(dataMat,2)
    scaleFactors(end+1:size(dataMat,2)) = 1;
end
dataMat = dataMat .* scaleFactors;


% Trim names to match column count (just safety)
names = names(1:size(dataMat,2));

% === Time Base ===
% fs = input('Enter the sample rate in Hz: ');
fs = 50000;
t = (0:N-1) / fs;

% === Plot all channels together ===
figure;
plot(t, dataMat, 'LineWidth', 1.2);
xlabel('Time (s)'); ylabel('Amplitude'); grid on;
title('TDMS Logged Signals');
legend(names, 'Interpreter','none', 'Location','best');   % show names

% === Plot each channel individually ===
for i = 1:size(dataMat,2)
    figure;
    plot(t, dataMat(:,i), 'LineWidth', 1.5);
    xlabel('Time (s)');
    ylabel(names{i});
    title(names{i});   % name-based title
    grid on;
end





