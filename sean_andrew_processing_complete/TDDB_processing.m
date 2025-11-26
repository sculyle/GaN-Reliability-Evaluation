%% === TDDB Data Plotter ===
% This script loads a CSV file containing 4 columns:
%   Vout1, Vout2, Vout3, Vout4
% that are extracted from tddb_v4 labview tests
% Sample Rate: 10 kHz

clc; clear; close all;

%% File settings
filename = 'TDDB_GaN9_GaN10_11_14.csv';      % <-- change to your file name
fs = 10;                 % sample rate in Hz

data = readmatrix(filename);

% Remove empty rows/columns (sometimes appear from Excel exports)
data = data(~all(isnan(data),2), :);

%% Data manipulation
Vout1 = data(:,1);
Vout2 = data(:,2);
Vout3 = data(:,3);
Vout4 = data(:,4);

numSamples = length(Vout1);

t = (0:numSamples-1) / fs;   % in seconds

% === Fix time resets (create continuous time vector) ===
t_fixed = t;  
offset = 0;

for i = 2:length(t)
    if t(i) < t(i-1)
        % increase offset by last value so far
        offset = offset + t(i-1);
    end
    t_fixed(i) = t(i) + offset;
end

% Replace time vector so it is the same across all tests (remove ...
%   resets/pauses
t = t_fixed;



%% Plotting

% ---- Vout1 ----
figure;
plot(t, Vout1, 'LineWidth', 1.4);
xlabel('Time (s)');
ylabel('Gate Current (I)');
title('Device 1 TDDB');
grid on;
saveas(gcf, 'Device1.png');

% ---- Vout2 ----
figure;
plot(t, Vout2, 'LineWidth', 1.4);
xlabel('Time (s)');
ylabel('Gate Current (I)');
title('Device 2 TDDB');
grid on;
saveas(gcf, 'Device2.png');

% ---- Vout3 ----
figure;
plot(t, Vout3, 'LineWidth', 1.4);
xlabel('Time (s)');
ylabel('Gate Current (I)');
title('Device 3 TDDB');
grid on;

% ---- Vout4 ----
figure;
plot(t, Vout4, 'LineWidth', 1.4);
xlabel('Time (s)');
ylabel('Gate Current (I)');
title('Device 4 TDDB');
grid on;

