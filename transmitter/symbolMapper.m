 % Function which maps bits to symbols. Will receive a bitstream with length
% divisible by 2.
function symbols = symbolMapper(bits)

bits=bits(:);

    % Check if bitstream is divisible by two
    if mod(length(bits), 2) == 1
        error("Cannot map a bitstream not divisible by two.")
        symbols = 0;
        return
    end
    M=4;
    symbols=pskmod(bits,M,pi/4,'gray',InputType='bit');
    % disp(symbols)
    % rxSig = awgn(symbols,20);
    % scatterplot(symbols);

    %scatterplot(symbols);

end

