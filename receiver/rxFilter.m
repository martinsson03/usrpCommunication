function filtered_symbols = rxFilter(received_signal)

    rolloff = 0.25; % MUST be same as in TX
    span = 10; % MUST be same as in TX
    sps = 4; % MUST be same as in TX

    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); %making filter

    filtered = filter(rrcFilter, 1, received_signal); %applying filter

    delay = span * sps / 2; % compensating for the delay caused by the filter
    filtern = filtered(delay+1:end);
    filtered_symbols = downsample(filtern, sps);
end
