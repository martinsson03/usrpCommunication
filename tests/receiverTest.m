function receiverTest()
    cfg = config();
    preamble = getPreambleBits();
    data = getBits(cfg.DATA.seed, cfg.DATA.length);
    packet = [preamble data];

    symbols = symbolMapper([packet packet packet]);
    receiver = sampleReceiver();
    receiver.receive(symbols);
end