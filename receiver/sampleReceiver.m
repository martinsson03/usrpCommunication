classdef sampleReceiver < handle
    properties
        cfg;
        preambleSamples;
        dataSamplesLength;
        historicalBER;
    end
    
    methods
        function obj = sampleReceiver()
            obj.cfg = config();
            % *2 because 4 sps and 2 bits per symbol
            obj.dataSamplesLength = obj.cfg.DATA.length * 2;
            obj.historicalBER = [];
            obj.preambleSamples = getPreambleSamples();
        end
        
        function receive(obj, samples)
            if length(samples) < obj.dataSamplesLength + length(obj.preambleSamples)
                warning("Passing to small chunks to sampleReceiver to detect packet.");
                return
            end
            
            [corr, lags] = xcorr(samples, obj.preambleSamples);

            [~, idx] = max(abs(corr));
            lag = lags(idx);

            figure;
            plot(lags, corr);
            xlabel('Lag');
            ylabel('Correlation');
            title('Cross-correlation vs Lag');
            grid on;

            % Continue if corr less than theshold
            if abs(corr(idx)) < obj.cfg.DATA.correlationThreshold
                return
            end

            if lag < 0 || lag > length(samples) - (obj.dataSamplesLength + length(obj.preambleSamples))
                fprintf("Sample outside buffer...\n");
                return
            end
            
            startIndex = lag + length(obj.preambleSamples) + 1;
            endIndex = startIndex + obj.dataSamplesLength - 1;
            obj.processSamples(samples(startIndex:endIndex));

        end


        function processSamples(obj, samples)
            fprintf("Number of samples: %i\n", length(samples))

            bits = symbolDecision(samples);
            if length(bits) ~= obj.cfg.DATA.length
                warning("Bits not matching in length...");
            end
            % Calculate ber
            expectedBits = getBits(obj.cfg.DATA.seed, obj.cfg.DATA.length);
            fprintf("Lenght of bits: %i\nLength of received bits: %i\n", length(expectedBits), length(bits));
            incorrect_bits = sum(bits(:) ~= expectedBits(:));
            BER = incorrect_bits / length(bits);
            fprintf("Achieved BER: %f\n", BER);
        end
    end
end