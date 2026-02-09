% Abstract class for defing how to interract with modems

classdef (Abstract) Modem
    properties
        M   % Modulation order
    end
    
    methods (Abstract)
        symbols = modulate(obj, bits)
        bits = demodulate(obj, symbols)
    end
end
