cfg = config();

sps = cfg.USRP.samplesPerSymbol;
span = cfg.FILTER.span;
figure;

% Get data
data = getTransmissionData();
fprintf("Length of data: %i\n", length(data));

% Generate data and map it to symbols
txSymbols = symbolMapper(data);

% Plot I/Q samples diagram
subplot(3, 3, 1);
plotConstellation(txSymbols);
xlim([-1 1])
ylim([-1 1])
fprintf("Samples after symbol mapper: %i\n", length(txSymbols));
title('After symbol mapping');

% Filter on TX side
txFilteredSymbols = txFilter(txSymbols);
subplot(3, 3, 2);
plotConstellation(txFilteredSymbols);
fprintf("Samples after tx filter: %i\n", length(txFilteredSymbols));
title('After tx RCC');


% Here is the "channel"

% Set noise parameter (0 or 1)
noise = 1;

% Set snr
snr = 20;

if noise 
    txFilteredSymbols = awgn(txFilteredSymbols,snr, 'measured'); % Add AWGN with variance sigma_2 to symbols
end

% Simulate phase offset
enable_phase_offset = 1;

if enable_phase_offset
    txFilteredSymbols = phase_offset(txFilteredSymbols);
end

% Simulate frequency offset
enable_frequency_offset = 0;
txFilteredSymbols = frequency_offset(txFilteredSymbols);


%title('After tx filtering')
 
%%% Samples received %%%
% Gain control
rxGainControlled = gainControl(txFilteredSymbols);
subplot(3, 3, 3);
plotConstellation(rxGainControlled);
fprintf("Samples after gain control: %i\n", length(rxGainControlled));
title('After gain control');

% RX filter
filtered_symbols = rxFilter(txFilteredSymbols);

% Downsampling
rx_sampled = filtered_symbols(sps*span+1:span*sps+1:end);

subplot(3, 3, 4);
plotConstellation(rx_sampled);
fprintf("Samples after rx filter: %i\n", length(rx_sampled));
title('After RX filtering and sampling');

% Time recovery
rxTimeRecovered = rx_sampled;%timingRecovery(rx_sampled);
subplot(3, 3, 5);
plotConstellation(rxTimeRecovered);
fprintf("Samples after time recovery: %i\n", length(rxTimeRecovered));
title('After timing recovery');

% Carrier recovery samples
rxCarrierRecovered = rxTimeRecovered;% carrierRecovery(rxTimeRecovered);
subplot(3, 3, 6);
plotConstellation(rxCarrierRecovered);
fprintf("Samples after carrier recovery: %i\n", length(rxCarrierRecovered));
title('After carrier recovery');

% Plot eye diagrams in separate figures
figure
eyediagram(real(filtered_symbols),2*sps)
title('Eye diagram - I channel')

figure
eyediagram(imag(filtered_symbols),2*sps)
title('Eye diagram - Q channel')

% Demodulate and register bits
bits = symbolDecision(rx_sampled)
dataReceiver().register(bits);
disp(length(bits))

total = 0;
correct = 0;

for i=1:length(data)
    if bits(i) == data(i)
        correct=correct+1;
    end

    total=total+1;
end

fprintf("Correct bits/Total bits: %f\n", correct/total)

% Helper Function
function plotConstellation(sig)
    scatter(real(sig), imag(sig), 10, '.');
    axis equal;
    grid on;
end
