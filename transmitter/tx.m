% Base script for the RX-side

% Init receiver and usrp
generator = dataGenerator();
usrp = getUSRP('TX');

disp('Starting to send data...');

bits = generator.generate();

while not isempty(bits)
    symbols = symbolMapper(bits);
    symbols = txFilter(symbols);
    usrp(symbols);

    % Generate new bits
    bits = generator.generate();
end