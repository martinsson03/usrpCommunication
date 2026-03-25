classdef sampleReceiver < handle
    properties
        cfg;
        sampleBuffer;
        preambleSamples;
        dataSamplesLength;
        historicalBER;
    end
    
    methods
        function obj = sampleReceiver()
            obj.cfg = config();
            obj.sampleBuffer = [];
            obj.dataSamplesLength = obj.cfg.DATA.length / 2;
            obj.historicalBER = [];
            obj.preambleSamples = symbolMapper(getPreambleBits);
        end
        

        function receive(obj, samples)
            obj.sampleBuffer = [obj.sampleBuffer samples];
            % Return if the preamble samples cant fit
            if length(obj.sampleBuffer) < length(obj.preambleSamples) + obj.dataSamplesLength
                return
            end
            

            while length(obj.sampleBuffer) > length(obj.preambleSamples)
                 % Calculate correlation
                [corr, lags] = xcorr(obj.sampleBuffer, obj.preambleSamples);
                index = find(corr > obj.cfg.DATA.correlationThreshold, 1, 'first');
                fprintf("Max corr %d\n", max(lags))
                % Clear buffer if no index is found
                if isempty(index)
                    obj.sampleBuffer = [];
                end
                % +1 because the lag is 0 indexed
                startIndex = round(lags(index) + 1) + obj.cfg.DATA.preamble.length;
                endIndex = startIndex + obj.dataSamplesLength;

                if endIndex > length(obj.sampleBuffer)
                    obj.sampleBuffer = obj.sampleBuffer(startIndex:end);
                    continue;
                end
                if startIndex < 0
                    obj.sampleBuffer = obj.sampleBuffer(endIndex + 1:end);
                    continue;
                end
                obj.processSamples(obj.sampleBuffer(startIndex:endIndex));

                % Move buffer forward
                obj.sampleBuffer = obj.sampleBuffer(endIndex + 1:end);

            end
            
            % Trim the buffer if too long
            if length(obj.sampleBuffer) > length(obj.preambleSamples) + obj.dataSamplesLength
                obj.sampleBuffer = obj.sampleBuffer(length(obj.sampleBuffer) - ...
                    length(obj.preambleSamples) + obj.dataSamplesLength:end);
            end

        end

        function processSamples(obj, samples)
            bits = symbolMapper(samples);
            if length(bits) ~= obj.cfg.DATA.length
                warning("Bits not matching in length...");
            end
            % Calculate ber
            incorrect_bits = sum(bits ~= getBits());
            BER = incorrect_bits / length(bits);
            obj.historicalBER(end+1) = BER;
            plot(obj.historicalBER);

            % Create plot if empty
            if isempty(obj.berPlotHandle)
                figure;
                obj.berPlotHandle = plot(obj.historicalBER);
                xlabel("Iteration");
                ylabel("BER");
                title("Bit Error Rate");
            else
            % Update existing plot
            set(obj.berPlotHandle, 'YData', obj.historicalBER, ...
                'XData', 1:length(obj.historicalBER));
            drawnow;
            end
        end
    end
end