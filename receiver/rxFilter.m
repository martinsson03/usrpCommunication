function filtered_symbols = rxFilter(received_signal)
<<<<<<< HEAD

    rolloff = 0.25; % MUST be same as in TX
    span = 10; % MUST be same as in TX
    sps = 1; % MUST be same as in TX
=======
    RX_config = config_filter(); % Get RX config
    rolloff = RX_config.rolloff; % alpha
    span = RX_config.span; % filter len per symbol
    sps = RX_config.sps; % samples per symbol
>>>>>>> e6b0b1a2173a8aa3a430fe2873ba7e16fd6630e2

    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); %making filter

    filtered = filter(rrcFilter, 1, received_signal); %applying filter

    delay = span / 2; % compensating for the delay caused by the filter
    filtern = filtered(delay+1:end);
    filtered_symbols = filtern;
end
