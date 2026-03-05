function filtered_symbols = txFilter(symboles)
    cfg = config(); % Get RX config
    rolloff = cfg.FILTER.rolloff; % alpha
    span = cfg.FILTER.span; % filter len per symbol


    sps = cfg.USRP.samplesPerSymbol; % samples per symbol
    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); % Creating filter

    cfg = config(); % Get RX config
    rolloff = cfg.FILTER.rolloff; % alpha
    span = cfg.FILTER.span; % filter len per symbol
    sps = cfg.USRP.samplesPerSymbol; % samples per symbol

    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); % Creating filter
    % filtered_symbols = filter(rrcFilter, 1, symboles); %applying filter

    filtered_symbols=upfirdn(symboles,rrcFilter,sps,1);
    

    delay = span / 2; % compensating for the delay caused by the filter
    filtered_symbols = filtered_symbols(delay+1:end);
end