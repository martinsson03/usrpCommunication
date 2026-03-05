function filtered_symbols = rxFilter(received_signal)
    cfg = config(); % Get RX config
    rolloff = cfg.FILTER.rolloff; % alpha
    span = cfg.FILTER.span; % filter len per symbol


    sps = cfg.USRP.samplesPerSymbol; % samples per symbol


    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); %making filter
    filtered = filter(rrcFilter, 1, received_signal); %applying filter

    delay = span / 2; % compensating for the delay caused by the filter
    filtern = filtered(delay+1:end);

    % filtern_update=filtern(1:sps:end); 
    % filtered_symbols = filtern_update; jämför med andra versionen
    filtered_symbols=filtern;

end
