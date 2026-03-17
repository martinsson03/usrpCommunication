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
filteredSymbols = rxFilter(rxGainControlled);
subplot(3, 3, 4);
plotConstellation(filteredSymbols);
fprintf("Samples after rx filter: %i\n", length(filteredSymbols));
title('After RX filtering');

delay = cfg.FILTER.span * cfg.USRP.samplesPerSymbol / 2;   % filter group delay in samples
filteredSymbols = filteredSymbols(delay+1:end-delay);

% Downsample from sps to 2 samples per symbol for Gardner TED
samples_2sps = filteredSymbols(1 : sps/2 : end);

% Time recovery
rxTimeRecovered = timingRecovery(samples_2sps);
subplot(3, 3, 5);
plotConstellation(rxTimeRecovered);
fprintf("Samples after time recovery: %i\n", length(rxTimeRecovered));
title('After timing recovery');


% Carrier recovery samples
rxCarrierRecovered = carrierRecovery(rxTimeRecovered);
subplot(3, 3, 6);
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
dataReceiver().register(bits);
fprintf("Received %i bits.\n", length(bits));

% Helper Function
function plotConstellation(sig)
    scatter(real(sig), imag(sig), 10, '.');
    axis equal;
    grid on;
end
