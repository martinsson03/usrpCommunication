barker_code = [1 1 1 1 1 0 0 1 1 0 1 0 1 0]';
barker_code = repmat(barker_code, 1, 1);
symbols = pskmod(barker_code, 4, pi/M, 'gray', 'InputType','bit');
[r, lags] = xcorr(symbols, 'normalized');
stem(lags, r, 'filled');
xlabel('Lag');
ylabel('Autocorrelation');
title('Normalized autocorrelation of padded Barker 13 Code with QPSK');
grid on;