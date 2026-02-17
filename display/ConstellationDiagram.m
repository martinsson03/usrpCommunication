classdef ConstellationDiagram < handle
    properties
        I_all;
        Q_all;
    end

    methods
        function obj = ConstellationDiagram()
            obj.I_all = [];
            obj.Q_all = [];
        end

        function plotSample(obj, sample)
            obj.I_all = [obj.I_all ; real(sample)];
            obj.Q_all = [obj.Q_all ; imag(sample)];
            
            figure(1);
            scatter(obj.I_all, obj.Q_all, 'filled');
            grid on;
            xlabel('In-phase (I)');
            ylabel('Quadrature (Q)');
            title('Constellation Diagram');
            axis equal;
        end
    end
end