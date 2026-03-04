function filtered_symboles = txFilter(symboles)

    rolloff = 0.25; %alpha
    span = 10; %filter len per symbol
    sps = 1; %samples per symbol
    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); %making filter
    %upsampling(adding zeros)

    filtered_symboles = filter(rrcFilter, 1, symboles); %applying filter

    delay = span / 2; % compensating for the delay caused by the filter
    filtered_symboles = filtered_symboles(delay+1:end);

end