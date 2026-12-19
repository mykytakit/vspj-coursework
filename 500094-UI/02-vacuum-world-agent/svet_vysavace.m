classdef svet_vysavace < handle
    properties
        N           % Rozmer mrizky
        mapa        % Matice smeti (0=ciste, 1=spinave)
    end
    
    methods
        function obj = svet_vysavace(N, hustota)
            % 1. Vytvoreni sveta
            obj.N = N;
            % Nahodne rozmisti smeti podle zadaneho procenta
            obj.mapa = rand(N, N) < hustota;
        end
        
        function vizualizuj(obj)
            % 2. Vizualizace
            imagesc(obj.mapa);
            colormap([1 1 1; 0.8 0.6 0.3]); % Bila=ciste, hnedal=smeti
            grid on;
            axis equal tight;
            title('Svet vysavace');
        end
        
        function stats = get_statistiky(obj)
            % 3. Statistiky
            ciste = sum(obj.mapa(:) == 0);
            spinave = sum(obj.mapa(:) == 1);
            total = numel(obj.mapa);
            procento_vycisteni = (ciste / total) * 100;
            
            stats = struct('ciste', ciste, 'spinave', spinave, ...
                           'procento', procento_vycisteni);
        end
        
        function vycisti_policko(obj, radek, sloupec)
            % 4. Vyvisti policko
            if radek >= 1 && radek <= obj.N && sloupec >= 1 && sloupec <= obj.N
                obj.mapa(radek, sloupec) = 0;
            end
        end
    end
end