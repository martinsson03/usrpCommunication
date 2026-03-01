function filtered_symboles = txFilter(symboles)
    filtered_symboles = symboles; 
    rolloff = 0.25; %alpha
    span = 10; %filter len per symbol
    sps = 4; %samples per symbol
    rrcFilter = rcosdesign(rolloff, span, sps, 'sqrt'); %making filter
    upsampled = upsample(symboles, sps); %upsampling(adding zeros)


    filtered_symboles = filter(rrcFilter, 1, upsampled); %applying filter

    delay = span * sps / 2; % compensating for the delay caused by the filter
    filtered_symboles = filtered_symboles(delay+1:end);

end