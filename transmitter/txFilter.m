function filtered_symboles = txFilter(symboles)
    TX_config = config_filter();
    rolloff = TX_config.rolloff; % alpha
    span = TX_config.span; % filter len per symbol
    sps = TX_config.sps; % samples per symbol
    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); % Creating filter
    upsampled = upsample(symboles, sps); %upsampling(adding zeros)

    filtered_symboles = filter(rrcFilter, 1, upsampled); %applying filter

    delay = span * sps / 2; % compensating for the delay caused by the filter
    filtered_symboles = filtered_symboles(delay+1:end);
    
end