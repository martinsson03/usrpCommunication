classdef dataReceiver < handle
    properties
        % Indicates the latest index which has been seen. Zero if preamble
        % as not been seen.
        preambleIndex;
        preambleBits;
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
            % Make preamble to binary row vector
            obj.preambleBits = de2bi(obj.cfg.DATA.preamble.value, ...
                obj.cfg.DATA.preamble.length, 'left-msb');
        end
        
        % Function called to register received bits
        function register(obj, bitstream)
            % If we are currently receiving a packet
            for k = 1:length(bitstream)
                preambleReceived = obj.preambleIndex == obj.cfg.DATA.preamble.length;
                % Find index of preamble
                currentBit = bitstream(k);
                if preambleReceived
                    % If preamble received, add the remaining bits
                    obj.addBit(currentBit);
                else
                    obj.checkAndMovePreamble(currentBit);
                end
            end
        end
        
        % Sets a bit in received bits. Before called, make sure that the
        % preamble has been sent.
        function addBit(obj, bit)
            obj.receivedBitsIndex = obj.receivedBitsIndex + 1;
            obj.receivedBits(obj.receivedBitsIndex) = bit;
            
            % Validate packet if full
            if obj.isFull()
                obj.validatePacket()
                obj.resetPacket();
            end
        end

        function checkAndMovePreamble(obj, bit)
            % +1 because we start at 0 and end at cfg.DATA.preamble.length
            indexToCheck = obj.preambleIndex + 1;
            bitToMatch = obj.preambleBits(indexToCheck);

            if bitToMatch == bit
                % If next bit in preamble is detected, move preambleIndex
                obj.preambleIndex = obj.preambleIndex + 1;
            else
                % Reset preambleIndex if not preamble
                obj.preambleIndex = 0;
            end
        end

        function isFull = isFull(obj)
            if obj.receivedBitsIndex == obj.cfg.DATA.length
                isFull = true;
            elseif obj.receivedBitsIndex > obj.cfg.DATA.length
                % Buffer overflow, something is wrong
                error("Packet has overflown.");
            else
                isFull = false;
            end
        end

        function validatePacket(obj)
            if obj.receivedBitsIndex ~= obj.cfg.DATA.length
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
            obj.receivedBits = zeros(1, obj.cfg.DATA.length);
            obj.receivedBitsIndex = 0;

            obj.preambleIndex = 0;
        end
    end
end