function sampled_symbols = rxFilter(received_signal)
    cfg = config(); % Get RX config
    rolloff = cfg.FILTER.rolloff; % alpha
    span = cfg.FILTER.span; % filter len per symbol

    sps = cfg.USRP.samplesPerSymbol; % samples per symbol

    rrcFilter = fliplr(rcosdesign(rolloff, span, sps, 'sqrt')); % Reverse filter to make matched filter
    filtered_symbols = filter(rrcFilter, 1, received_signal); % Applying matched filter
   
    sampled_symbols = filtered_symbols(sps*span+1:span*sps+1:end)/sps;
    % delay = span / 2; % compensating for the delay caused by the filter
    % filtern = filtered(delay+1:end);
    % filtered_symbols = filtern;
end
