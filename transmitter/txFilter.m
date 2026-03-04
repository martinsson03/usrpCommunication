function filtered_symboles = txFilter(symboles)
    cfg = config(); % Get TX config
    rolloff = cfg.FILTER.rolloff; % alpha
    span = cfg.FILTER.span; % filter len per symbol
    sps = cfg.USRP.samplesPerSymbol; % samples per symbol


    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); % Creating filter

    filtered_symboles = filter(rrcFilter, 1, symboles); %applying filter

    delay = span / 2; % compensating for the delay caused by the filter
    filtered_symboles = filtered_symboles(delay+1:end);
end