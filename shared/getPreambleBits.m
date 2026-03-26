function bits = getPreambleBits()
    cfg = config();
    preambleValue = cfg.DATA.preamble.value;
    bits = de2bi(preambleValue, cfg.DATA.preamble.length, 'left-msb');
end