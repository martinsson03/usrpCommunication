clear; close all; clc;

cfg = config();

% Parameters
M = 4;                      % 4 for QPSK
numSymbols = 10000;
sps = 4;                    % samples per symbol
SNR = 30;                   % dB
freqOffset = 0;             % normalized freq offset
phaseOffset = pi/8;

% Generate TX Data
txBits = randi([0 1], numSymbols*log2(M), 1);
txSymbols = qammod(txBits, M, ...
    'InputType','bit', ...
    'UnitAveragePower', true);
fprintf('TX symbols: %d\n', length(txSymbols));

% Upsample + TX Filter (RRC)
rrc = rcosdesign(0.35, 8, sps);
txWave = upfirdn(txSymbols, rrc, sps);
fprintf('TX waveform after upsampling/filtering: %d samples\n', length(txWave));

% Channel Impairments
n = (0:length(txWave)-1).';
rxWave = txWave .* exp(1j*(2*pi*freqOffset*n + phaseOffset));
rxWave = awgn(rxWave, SNR, 'measured');
fprintf('RX waveform after channel impairments: %d samples\n', length(rxWave));

figure;

% Raw Received
subplot(3,3,1);
plotConstellation(rxWave);
title('Raw RX');

% Gain Control
gcOut = gainControl(rxWave);
fprintf('After Gain Control: %d samples\n', length(gcOut));
subplot(3,3,2);
plotConstellation(gcOut);
title('After Gain Control');

% RX Filter
filtOut = rxFilter(gcOut);
fprintf('After RX Filter: %d samples\n', length(filtOut));
subplot(3,3,3);
plotConstellation(filtOut);
title('After RX Filter');

% Timing Recovery
timingOut = timingRecovery(filtOut);
fprintf('After Timing Recovery: %d samples\n', length(timingOut));
subplot(3,3,4);
plotConstellation(timingOut);
title('After Timing Recovery');

% Carrier Recovery
carrierOut = carrierRecovery(timingOut);
fprintf('After Carrier Recovery: %d samples\n', length(carrierOut));
subplot(3,3,5);
plotConstellation(carrierOut);
title('After Carrier Recovery');

% Symbol Decision
rxBits = symbolDecision(carrierOut);
fprintf('Received bits: %d\n', length(rxBits));

% BER Calculation
minLen = min(length(rxBits), length(txBits));
[numErr, ber] = biterr(txBits(1:minLen), rxBits(1:minLen));
fprintf('BER = %g\n', ber);

% Helper Function
function plotConstellation(sig)
    scatter(real(sig), imag(sig), 10, '.');
    axis equal;
    grid on;
end

display(txBits(1:10));
display(rxBits(1:10));