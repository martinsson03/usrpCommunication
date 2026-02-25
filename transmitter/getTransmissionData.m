% Function to retreive bitstream to send. Retreives data and add the
% preamble. The data comming from this function is ready to be modulated.
function data = getTransmissionData()
    cfg = config();
    generatedBits = getBits(cfg.DATA.seed, cfg.DATA.length);
    data = [cfg.DATA.preamble generatedBits];
end