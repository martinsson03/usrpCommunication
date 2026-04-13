clear all;

cfg = config();

% Set parameters
M = cfg.DATA.M;
N = cfg.OFDM.N;
cyclic_prefix = cfg.OFDM.CP;

% Get preamble bits
barker_bits = getPreambleBits();

% Modulate preamble
barker_symbols = pskmod(barker_bits, 2, 'InputType','bit'); % Modulate barker with BSPK!
active_carriers = size(barker_symbols, 1); % Get active subcarriers

% Get CFO preamble bits
X = zeros(N,1);

% Use only EVEN N (classic Schmidl & Cox design)
X(2:2:end) = pskmod(randi([0 1], N/2, 1), 2);

% Time-domain OFDM symbol
ifftCFO = ifft(X, N);

% Schmidl & Cox structure: repetition in time
ifftSC = [ifftCFO; ifftCFO];

% Set amount of symbols and generate information bits
upper = floor(active_carriers/2);
lower = -upper;

if mod(active_carriers, 2) ~= 0
    % odd number → include one extra positive carrier
    upper = upper + 1;
end
zeros_end = zeros(1, N/2 - upper); % Pad with zeros at end
zeros_start = zeros(1, N/2 + lower); % Pad with zeros at start
mask = [zeros_start lower:-1 1:upper zeros_end]
mask = fftshift(mask) % Shift indices such that positive indexes come first. 
fprintf("Upper: %d\nLower: %d\nIndices fft: %d\n", upper, lower, length(mask));

% Zero vector for preamble to match FFT size
ofdmBarker = zeros(N, 1)
ofdmBarker(mask ~= 0) = barker_symbols % Set symbols in active carriers

% Generate data bits
n = active_carriers*20;
n_ofdm_symbols = n/N;
cp = round(cyclic_prefix*n_ofdm_symbols);

ofdm_bits = randi([0 1], n*log2(M), 1); % Generate bits
save('ofdm_bits.mat', 'ofdm_bits'); % Save ofdm bits

symbols = symbolMapper(ofdm_bits);
symbols = reshape(symbols, active_carriers, []);
ofdmSymbols = zeros(active_carriers, n/active_carriers);
ofdmSymbols(mask ~= 0, :) = symbols;


% IFFT
ifftData = ifft(ofdmSymbols);
ifftBarker = ifft(ofdmBarker);
ifftFrame = [ifftBarker(:); ifftSC(:); ifftData(:)];

% Add cyclic prefix to start of time domain data
frame_cp = [ifftFrame(end-cp+1:end); ifftFrame];

fprintf("Subcarriers: %d\nOFDM symbols: %d\n", N, n_ofdm_symbols);

% Channel: add AWGN and flatten data to be transmitted
channel_data = [zeros(123, 1); ifftFrame; zeros(223, 1)];
channel_data = channel(channel_data);

% Receiver
% Frame synchronization
offset = timingRecovery(channel_data, ifftBarker(:)); % Calculate offset
endIdxBarker = offset+length(ifftBarker(:)); 
endIdxSC = endIdxBarker+length(ifftSC(:));
endIdx = endIdxSC+length(ifftData(:))-1;
extracted_barker = channel_data(offset:endIdxBarker-1);
extracted_SC = channel_data(endIdxBarker:endIdxSC-1);
extracted = channel_data(endIdxSC:endIdx);

% CFO estimation
cfo_est = cfo_estimation(extracted_SC, N);

% Apply CFO correction on extracted
n = (0:length(extracted)-1).';
n_barker = (0:length(extracted_barker)-1).';
extracted_barker = extracted_barker .* exp(-1j*2*pi*cfo_est*n_barker);
extracted_corrected = extracted .* exp(-1j*2*pi*cfo_est*n);

% Reshape to original matrix form and go back to frequency domain.
extracted_matrix = reshape(extracted, N, []);
fft_extracted = fft(extracted_matrix);

extracted_matrix_corrected = reshape(extracted_corrected, N, []);
fft_extracted_corrected = fft(extracted_matrix_corrected);

fft_extracted_barker = fft(extracted_barker);

% Phase recovery on each subcarrier
H = channel_estimation(fft_extracted_barker, ofdmBarker);

fft_extracted_fixed = fft_extracted_corrected./H;

% Flatten 
dataSymbols = fft_extracted(mask ~= 0, :);
dataSymbols = dataSymbols(:); % Flatten matrix

dataSymbols_fixed = fft_extracted_fixed(mask ~= 0, :);
dataSymbols_fixed = dataSymbols_fixed(:);
[estimated_bits, constellation] = symbolDecision(dataSymbols);

evm = 100*rms(constellation-dataSymbols)/rms(constellation);
c = sum(estimated_bits ~= ofdm_bits);

fprintf("BER: %f\nEVM: %f%%\n", c/length(ofdm_bits), evm);

scatterplot(dataSymbols);
scatterplot(dataSymbols_fixed)

% Send each ofdm symbol separetly?