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
            obj.dataSamplesLength = obj.cfg.DATA.length / 2;
            obj.historicalBER = [];
            obj.preambleSamples = symbolMapper(getPreambleBits);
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

            if lag < 1 || lag > length(samples) - (obj.dataSamplesLength + length(obj.preambleSamples))
                fprintf("Sample outside buffer...\n");
                return
            end
            
            startIndex = lag + 1;
            endIndex = startIndex + obj.dataSamplesLength - 1;
            obj.processSamples(samples(startIndex:endIndex));

        end


        function processSamples(obj, samples)
            fprintf("Number of samples: %i", length(samples))
            bits = symbolDecision(samples);
            if length(bits) ~= obj.cfg.DATA.length
                warning("Bits not matching in length...");
            end
            % Calculate ber
            incorrect_bits = sum(bits ~= getBits(obj.cfg.DATA.seed, obj.cfg.DATA.length));
            BER = incorrect_bits / length(bits);
            fprintf("Achieved BER: %f\n", BER);
        end
    end
end