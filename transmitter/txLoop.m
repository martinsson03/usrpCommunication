function tx_loop()
    usrp = getUSRP('TX');
    data = getTransmissionData();

    while true
        samples = symbolMapper(data);
        filteredSamples = txFilter(samples);
        usrp(filteredSamples);
    end
end