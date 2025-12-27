clc; clear; close all;

% --- Simulation Parameters ---
fs = 20000;             % Sampling frequency
t = 0:1/fs:0.1;         % Time vector (0.1 seconds)

% --- Signal Generation ---
Am = 1; fm = 35;
m = Am * cos(2*pi*fm*t);  % Message Signal

Ac = 1; fc = 600;
c = Ac * cos(2*pi*fc*t);  % Carrier Signal

beta = 8;
% FM Modulated Signal Equation
y = Ac * cos(2*pi*fc*t + beta * sin(2*pi*fm*t));

% --- Demodulation Process ---
% 1. Slope Detection (Differentiation & Rectification)
y_diff = diff([y, y(end)]); 
y_env = abs(y_diff);

% 2. Zero-Phase Filtering (Forward-Backward Technique)
% We filter twice (forward and reverse) to eliminate phase delay
windowSize = round(fs/fc * 1.5); 
b = (1/windowSize)*ones(1,windowSize);
a = 1;

z_temp = filter(b, a, y_env);      % Filter forward
z_temp = flip(z_temp);             % Flip signal
z_temp = filter(b, a, z_temp);     % Filter backward
z = flip(z_temp);                  % Restore orientation

% 3. Signal Cleanup
z = z - mean(z);                   % Remove DC offset
z = z / max(abs(z));               % Normalize amplitude to match original

% --- Visualization ---
figure('Color', 'w');

% Plot Message
subplot(4,1,1);
plot(t, m, 'b', 'LineWidth', 1.5);
title('Message Signal');
axis([0 0.1 -1.2 1.2]); grid on;
set(gca, 'XTickLabel', []); 

% Plot Carrier
subplot(4,1,2);
plot(t, c, 'w', 'LineWidth', 1);
title('Carrier Signal');
axis([0 0.1 -1.2 1.2]); grid on;
set(gca, 'XTickLabel', []); 

% Plot FM Signal
subplot(4,1,3);
plot(t, y, 'LineWidth', 1);
title('Frequency Modulated Signal');
axis([0 0.1 -1.2 1.2]); grid on;
set(gca, 'XTickLabel', []); 

% Plot Demodulated Signal
subplot(4,1,4);
plot(t, z, 'r', 'LineWidth', 1.5); 
title('demodulated signal');
axis([0 0.1 -1.2 1.2]); grid on;
xlabel('Time (s)');