function filtered_symbols = txFilter(symbols)
    cfg = config(); % Get RX config
    rolloff = cfg.FILTER.rolloff; % alpha
    span = cfg.FILTER.span; % filter len per symbol
    sps = cfg.USRP.samplesPerSymbol; % samples per symbol
    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); % Creating filter
    filtered_symbols = [];
    for i = 1:length(symbols)
        filtered_symbols=[filtered_symbols symbols(i)*rrcFilter];
    end
end