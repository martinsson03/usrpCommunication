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

% Simulate channel
simulatedSamples = channel(txFilteredSymbols);
subplot(3, 3, 3);
plotConstellation(simulatedSamples);
fprintf("Samples after channel simulation: %i\n", length(simulatedSamples));
title("After channel simulation");

%%% Samples received %%%
% Gain control
rxGainControlled = gainControl(simulatedSamples);
subplot(3, 3, 4);
plotConstellation(rxGainControlled);
fprintf("Samples after gain control: %i\n", length(rxGainControlled));
title('After gain control');

% RX filter
filteredSymbols = rxFilter(rxGainControlled);
subplot(3, 3, 4);
plotConstellation(filteredSymbols);
fprintf("Samples after rx filter: %i\n", length(filteredSymbols));
title('After RX filtering');

delay = cfg.FILTER.span * cfg.USRP.samplesPerSymbol / 2;   % filter group delay in samples
filteredSymbols = filteredSymbols(delay+1:end-delay);

% Downsample from sps to 2 samples per symbol for Gardner TED
samples_2sps = filteredSymbols(1 : sps/2 : end);
filtered_symbols = rxFilter(rxGainControlled);

% Downsampling
rx_sampled = filtered_symbols(sps*span+1:span*sps+1:end);

subplot(3, 3, 5);
plotConstellation(rx_sampled);
fprintf("Samples after rx filter: %i\n", length(rx_sampled));
title('After RX filtering and sampling');

% Time recovery
rxTimeRecovered = rx_sampled;%timingRecovery(rx_sampled);
subplot(3, 3, 6);
plotConstellation(rxTimeRecovered);
fprintf("Samples after time recovery: %i\n", length(rxTimeRecovered));
title('After timing recovery');


% Carrier recovery samples
rxCarrierRecovered = rxTimeRecovered;% carrierRecovery(rxTimeRecovered);
subplot(3, 3, 7);
plotConstellation(rxCarrierRecovered);
fprintf("Samples after carrier and phase recovery: %i\n", length(rxCarrierRecovered));
title('After carrier recovery');


plotEyeDiagrams = 0;
if plotEyeDiagrams  
    % Plot eye diagrams in separate figures
    figure
    eyediagram(real(filteredSymbols),2*sps)
    title('Eye diagram - I channel')

    figure
    eyediagram(imag(filteredSymbols),2*sps)
    title('Eye diagram - Q channel')
end
% Demodulate and register bits
bits = symbolDecision(rxTimeRecovered);
bits = symbolDecision(rx_sampled);
dataReceiver().register(bits);
fprintf("Received %i bits.\n", length(bits));

% Helper Function
function plotConstellation(sig)
    scatter(real(sig), imag(sig), 10, '.');
    axis equal;
    grid on;
end
