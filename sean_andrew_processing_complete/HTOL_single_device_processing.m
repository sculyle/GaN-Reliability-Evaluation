%% Single-channel HTOL File readings:
% CSV File Structure: (time [s], voltage [V], temperature [°C])
filename  = 'for_presentation_11_16.csv';
delimiter = ',';

% Data import
data = readmatrix(filename, 'Delimiter', delimiter);
data = data(~all(isnan(data),2), ~all(isnan(data),1)); 
% data = data(1:14000, :); -- uncomment if you have to cut off data early
[numSamples, numColumns] = size(data);

% Expect exactly 3 columns: time,voltage | temperature
if numColumns < 3
    error('File must have at least 3 columns: time, voltage, temperature.');
end

% Extract columns 
t     = data(:,1);      % time in seconds (already absolute time)
channels = data(:,2:3); % voltage + temperature
numChannels = size(channels,2);

% Fix time resets (create continuous time vector)
t_fixed = t;  
offset = 0;

for i = 2:length(t)
    if t(i) < t(i-1)
        % time has reset → increase offset by last value so far
        offset = offset + t(i-1);
    end
    t_fixed(i) = t(i) + offset;
end

% Replace time vector
t = t_fixed;

% Name channels
channelNames = {'D', 'T_D2'};  % 2 channels: voltage, temperature
if numChannels ~= numel(channelNames)
    error('Number of channels in data (%d) does not match names (%d).', ...
        numChannels, numel(channelNames));
end

% Push named variables to base (optional)
for k = 1:numChannels
    assignin('base', channelNames{k}, channels(:,k));
end
D    = channels(:,1);   % voltage (V)
T_D2 = channels(:,2);   % temperature (°C)

fprintf('Loaded "%s": %d samples, channels = [time, %s, %s].\n', ...
    filename, numSamples, channelNames{1}, channelNames{2});


% User inputs
vcc       = input('Enter Vcc (V): ');                  % e.g. 12 
mV_per_A  = input('Enter resistor sensor sensitivity (mV/A): ');% e.g. 100 for 100 mV/A
% This value depends on the resistor values, ususally 10, but 20 when
% resistor value is doubled

% Calcuate Vds and Ids values
D_vds = vcc - D;                  % V_DS
D_i   = D * mV_per_A;     % Current = V / (mV/A converted to V/A)

%% Plots

% VSNS (voltage)
figure;
plot(t, D, 'LineWidth', 1.5);
xlabel('Time (s)'); ylabel('Voltage (V)');
title('VSNS'); grid on;
saveas(gcf, 'VSNS_A.png');


% V_DS
figure;
plot(t, D_vds, 'LineWidth', 1.5);
xlabel('Time (s)'); ylabel('V_{DS} (V)');
title('V_{DS}'); grid on;
saveas(gcf, 'VSNS_B.png');

% Current
figure;
plot(t, D_i, 'LineWidth', 1.5);
xlabel('Time (s)'); ylabel('Current (A)');
title('I_{DS}'); grid on;
saveas(gcf, 'VSNS_C.png');

% Temperature (full)
figure;
plot(t, T_D2, 'LineWidth', 1.5);
xlabel('Time (s)'); ylabel('Temperature (°C)');
title('Junction Temperature'); grid on;
saveas(gcf, 'VSNS_D.png');

% Temperature (t >= 150 s)
idx = t >= 150;
if any(idx)
    figure;
    plot(t(idx), T_D2(idx), 'LineWidth', 1.5);
    xlabel('Time (s)'); ylabel('Temperature (°C)');
    title('Temperature (T\_D2), t \ge 150 s'); grid on;
else
    warning('No samples with t >= 150 s; skipping zoomed temperature plot.');
end

%% === Quick summary ===
fprintf('Summary:\n');
fprintf('  V range:   [%.3f, %.3f] V\n', min(D), max(D));
fprintf('  VDS range: [%.3f, %.3f] V (Vcc=%.3f)\n', min(D_vds), max(D_vds), vcc);
fprintf('  I range:   [%.3f, %.3f] A (sens = %g mV/A)\n', min(D_i), max(D_i), mV_per_A);
fprintf('  T range:   [%.2f, %.2f] °C\n', min(T_D2), max(T_D2));
