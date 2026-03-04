function filtered_symbols = rxFilter(received_signal)
    RX_config = config_filter(); % Get RX config
    rolloff = RX_config.rolloff; % alpha
    span = RX_config.span; % filter len per symbol
    sps = RX_config.sps; % samples per symbol

    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); %making filter

    filtered = filter(rrcFilter, 1, received_signal); %applying filter

    delay = span * sps / 2; % compensating for the delay caused by the filter
    filtern = filtered(delay+1:end);
    filtered_symbols = downsample(filtern, sps);
end
