function bits = getPreambleBits()
    cfg = config();
    preambleValue = cfg.DATA.preamble.value;
    % Convert the value to a bit vector of the specified width
    bits = de2bi(preambleValue, 'left-msb');  % row vector
end