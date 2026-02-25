% Function to retreive bitstream to send
function data = generateData()
    cfg = config();
    generatedBits = getBits(cfg.DATA.seed, cfg.DATA.length);
    data = [cfg.DATA.preamble generatedBits];
end