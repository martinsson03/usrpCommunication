classdef dataReceiver < handle
    properties
        % If we are in the middle of receiving a packet (seen the preamble)
        startedReceivingPacket;
        receivedBits;
        cfg;
    end

    methods
        % Constructor
        function obj = dataReceiver()
            startedReceivingPacket = false;
            % allocate memory
            receivedBits = zeros(10000);
            cfg = config();
        end
        
        % Function called to register received bits
        function register(obj, bitstream)
            if obj.receivedBits == true
                obj.receivedBits = [obj.receivedBits bitstream]
                return
            end
            % Find index of preamble
            index = findPreamble(bitstream);
            if index = -1
                return;
            end
            disp("Recognized packet");
            obj.startedReceivingPacket = true;
            obj.receivedBits = bitstream(index:end);
        end

        % Function to find the preamble and return the index. Returns -1 if
        % no preamble is found
        function index = findPreamble(obj, bitstream)
            windowSize = 32;
            for k = 1:size(bitstream)
                currentWindow = bitstream(k : k + windowSize - 1);
                if currentWindow = obj.cfg.DATA.preamble
                    return k + windowSize;
                end
            end
            return -1;
        end
    end
end