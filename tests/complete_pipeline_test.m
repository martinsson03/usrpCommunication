clear all;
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

% Add zeros before and after data
addon1 = zeros(100, 1);
addon2 = zeros(300, 1);
txFilteredSymbols = [addon1; txFilteredSymbols; addon2];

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

% Find STO %
% Get preamble
preamble = getPreambleBits();
preamble_symbols = symbolMapper(preamble);
preamble_filtered = txFilter(preamble_symbols);

% Calculate offset
offset = timingRecovery(rxGainControlled, preamble_filtered);
endIdx = offset+cfg.USRP.rx.totalDataLength-1;
extracted_symbols = rxGainControlled(offset:endIdx);

% RX filter
filteredSymbols = rxFilter(extracted_symbols);
subplot(3, 3, 4);
plotConstellation(filteredSymbols);
fprintf("Samples after rx filter: %i\n", length(filteredSymbols));
title('After RX filtering');

% Time recovery
delay = sps*span;
% downsample
filteredSymbols = filteredSymbols(delay+1:end-delay);%timingRecovery(filteredSymbols);
rxTimeRecovered = filteredSymbols(1:sps:end);
preamble_recovered = rxTimeRecovered(1:14);
phase_offset = phaseRecovery(preamble_recovered, preamble_symbols);
correctedSignal = rxTimeRecovered * exp(-1j * (phase_offset));

subplot(3, 3, 5);
plotConstellation(rxTimeRecovered);
fprintf("Samples after time recovery: %i\n", length(rxTimeRecovered));
title('After timing recovery');

% Carrier recovery samples
% rxCarrierRecovered = carrierRecovery(rxTimeRecovered');
% subplot(3, 3, 6);
% plotConstellation(rxCarrierRecovered);
% fprintf("Samples after carrier and phase recovery: %i\n", length(rxCarrierRecovered));
% title('After carrier recovery');


plotEyeDiagrams = 0;
if plotEyeDiagrams  
    % Plot eye diagrams in separate figures
    eyediagram(real(filteredSymbols),sps)
    title('Eye diagram - I channel')

    eyediagram(imag(filteredSymbols),sps)
    title('Eye diagram - Q channel')
end

% Demodulate and register bits
[bits, constellation] = symbolDecision(correctedSignal);

receiver = dataReceiver();
receiver.register(bits);
fprintf("Received %i bits.\n", length(bits));

% Compute BER
N = min(length(data), length(bits));
error_bits = sum(data' ~= bits); 
BER =  error_bits / N;

fprintf("BER: %f\n", BER);
% Compute EVM: 
diff = sqrt(sum(abs(correctedSignal - constellation).^2)); 
EVM = diff / sum(abs(constellation).^2)*100;
fprintf("EVM: %f\n", EVM);

figure
scatterplot(rxTimeRecovered)
title('AWGN channel original')
figure
scatterplot(correctedSignal)
title('AWGN channel corrected')
txt = sprintf('BER = %.2e\nEVM = %.2f%%', BER, EVM);
xlims = xlim;
ylims = ylim;
text(xlims(1)+0.3*(xlims(2)-xlims(1)), ylims(2)-0.1*(ylims(2)-ylims(1)), txt, ...
     'FontSize',12,'Color','w','FontWeight','bold');

% Helper Function
function plotConstellation(sig)
    scatter(real(sig), imag(sig), 10, '.');
    axis equal;
    grid on;
end
