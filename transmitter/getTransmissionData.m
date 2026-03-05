% Function to retreive bitstream to send. Retreives data and add the
% preamble. The data comming from this function is ready to be modulated.
function data = getTransmissionData()
    cfg = config();
    generatedBits = getBits(cfg.DATA.seed, cfg.DATA.length);
    preamble = de2bi(cfg.DATA.preamble.value, cfg.DATA.preamble.length, 'left-msb');
    
    padding = repmat([0 1], 1, cfg.DATA.padding);

    data = [padding preamble generatedBits padding];
end