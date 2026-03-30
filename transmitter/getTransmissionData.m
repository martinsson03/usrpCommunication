% Function to retreive bitstream to send. Retreives data and add the
% preamble. The data comming from this function is ready to be modulated.
function data = getTransmissionData()
    cfg = config();
    generatedBits = getBits(cfg.DATA.seed, cfg.DATA.length);
    preamble = getPreambleBits();
    
    %padding = repmat(0, 1, cfg.DATA.padding);

    %data = [padding preamble generatedBits padding];
    data = [preamble generatedBits];
end