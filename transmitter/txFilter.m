function filtered_symbols = txFilter(symbols)
    cfg = config(); % Get RX config
    rolloff = cfg.FILTER.rolloff; % alpha
    span = cfg.FILTER.span; % filter len per symbol
    sps = cfg.USRP.samplesPerSymbol; % samples per symbol
    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); % Creating filter
    filtered_symbols = upsample(symbols, sps);
    filtered_symbols = conv(filtered_symbols, rrcFilter);
end