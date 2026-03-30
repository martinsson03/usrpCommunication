function bits = getPreambleBits()
    cfg = config();
    bits = cfg.DATA.preamble.value;
end