% Function which maps bits to symbols. Will receive a bitstream with length
% divisible by 2.
function symbols = symbolMapper(bits)
    % Check if bitstream is divisible by two
    if mod(length(bits), 2) == 1
        warning("Cannot map a bitstream not divisible by two.")
        symbols = 0;
        return
    end
    symbols = 0;
end