% Object used to create the bitstream to be sent
classdef dataGenerator < handle
    properties

    end

    methods
        % Constructor
        function obj = dataGenerator()
            
        end
        
        % Function called to generate bits. Will return an empty vector
        % when all data is sent.
        function bits = generate()
            bits = 0;
        end
       
    end
end