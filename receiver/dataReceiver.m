classdef dataReceiver < handle
    properties
        % Indicates the latest index which has been seen. Zero if preamble
        % as not been seen.
        preambleIndex;
        % Index in receivedBits which has been added.
        receivedBitsIndex;
        receivedBits;
        cfg;
    end

    methods
        % Constructor
        function obj = dataReceiver()
            obj.preambleIndex = 0;
            obj.receivedBitsIndex = 0;
            obj.cfg = config();
            % Pre allocate with zeros
            obj.receivedBits = zeros(1, obj.cfg.DATA.length);
        end
        
        % Function called to register received bits
        function register(obj, bitstream)
            % If we are currently receiving a packet
            for k = 1:length(bitstream)
                preambleReceived = obj.preambleIndex == obj.cfg.DATA.preamble.length;
                % Find index of preamble
                if preambleReceived

                else
                    
                end
            end
        end

        function addBits(obj, bitstream)
            remainingSpace = obj.cfg.DATA.length - obj.receivedBitsLength;
            bitsToCopy = min(remainingSpace, length(bitstream));

            obj.receivedBits( ...
                obj.receivedBitsLength + 1 : ...
                obj.receivedBitsLength + bitsToCopy) = ...
                bitstream(1:bitsToCopy);

            obj.receivedBitsLength = obj.receivedBitsLength + bitsToCopy;
            if obj.receivedBitsLength == obj.cfg.DATA.length
                fprintf("Received complete packet. Validating...\n");
                obj.validatePacket();
                obj.resetPacket();
            end
        end

        % Function to find the preamble and return the index. Returns -1 if
        % no preamble is found
        function index = findPreamble(obj, bitstream)
            windowSize = obj.cfg.DATA.preamble.length;
            % Get preamble and convert it to a row vector
            preamble = de2bi(obj.cfg.DATA.preamble.value, obj.cfg.DATA.preamble.length, 'left-msb');
            for k = 1:length(bitstream) - windowSize + 1
                currentWindow = bitstream(k : k + windowSize - 1);
                if isequal(currentWindow, preamble)
                    index = k + windowSize;
                    return;
                end
            end
            index = -1;
        end

        function validatePacket(obj)
            if obj.receivedBitsLength ~= obj.cfg.DATA.length
                error("Tried to validate backet which is not full.\n");
            end
            amountOfWrongBits = 0;
            correctBits = getBits(obj.cfg.DATA.seed, obj.cfg.DATA.length);
           if length(correctBits) ~= length(obj.receivedBits)
               error("Length of validation and correct bits is not the same. " + ...
                   "Wrong data has been sent.\n")
           end
           for k=1:length(obj.receivedBits)
                correctBit = correctBits(k);
                receivedBit = obj.receivedBits(k);
                if correctBit ~= receivedBit
                    amountOfWrongBits = amountOfWrongBits + 1;
                end
           end
           fprintf("Received packet with BER %f\n", amountOfWrongBits / length(correctBits))

        end

        function resetPacket(obj)
            obj.startedReceivingPacket = false;
            obj.cfg = config();
            obj.receivedBits = zeros(1, obj.cfg.DATA.length);
            obj.receivedBitsLength = 0;
        end
    end
end