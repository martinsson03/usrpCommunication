function recovered_samples = timingRecovery(samples)
    persistent cfg;
    persistent symbolSync

    if isempty(cfg)
        cfg = config();
    end

    if isempty(symbolSync)
        symbolSync = comm.SymbolSynchronizer( ...
            'SamplesPerSymbol', cfg.USRP.samplesPerSymbol, ...
            'NormalizedLoopBandwidth', 0.01, ...
            'DampingFactor', 1.0, ...
            'TimingErrorDetector', 'Gardner (non-data-aided)');
    end

    recovered_samples = symbolSync(samples);
end