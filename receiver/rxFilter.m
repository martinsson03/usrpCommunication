function filtered_symbols = rxFilter(received_signal)
    cfg = config(); % Get RX config
    rolloff = cfg.FILTER.rolloff; % alpha
    span = cfg.FILTER.span; % filter len per symbol

    sps = cfg.USRP.samplesPerSymbol; % samples per symbol

    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt');
    filtered_symbols = conv(rrcFilter, received_signal, "full"); % Applying matched filter
end
