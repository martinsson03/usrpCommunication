function filtered_symbols = rxFilter(received_signal)
    cfg = config(); % Get RX config

    rolloff = cfg.FILTER.rolloff; % alpha
    span = cfg.FILTER.span; % filter len per symbol
    sps = cfg.USRP.samplesPerSymbol; % samples per symbol

    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); % Get filter coefficients
    filtered_symbols = conv(received_signal, rrcFilter); % Applying matched filter (no downsampling)
end
