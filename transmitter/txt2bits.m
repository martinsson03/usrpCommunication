function bits = txt2bits(text)
    % Convert text to ascii
    ascii_vals = double(text);

    % Convert the ascii values to binary.
    bin_str = dec2bin(ascii_vals, 8);

    bits = bin_str - '0';
end