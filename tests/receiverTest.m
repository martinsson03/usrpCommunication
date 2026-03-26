function receiverTest()
    bits = getTransmissionData();
    symbols = symbolMapper(data);
    symbols = txFilter(rxFilter(symbols));
end