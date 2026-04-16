function [correlation, timing_offset] = timingRecovery(symbols, preamble_symbols)
   
    % Here is the old timing recovery code (Gardner)
    % persistent cfg;
    % persistent symbolSync
    % 
    % if isempty(cfg)
    %     cfg = config();
    % end
    % 
    % if isempty(symbolSync)
    %     symbolSync = comm.SymbolSynchronizer( ...
    %         'SamplesPerSymbol', cfg.USRP.samplesPerSymbol, ...
    %         'NormalizedLoopBandwidth', 0.01, ...
    %         'DampingFactor', 1.0, ...
    %         'TimingErrorDetector', 'Gardner (non-data-aided)');
    % end
    % recovered_samples = symbolSync(samples');

    % Preamble sync starts here
    [r, lags] = xcorr(symbols, preamble_symbols);
    %stem(lags, abs(r));
    [correlation, idx] = max(abs(r));
    lag = lags(idx);

    timing_offset = lag+1;
end