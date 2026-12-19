function [bezpecna, miny_nalezene] = miny_agent(miny)
% MINY_AGENT - Logicky agent pro Miny s bazi znalosti
%
% Vstup:  miny           - struktura hry (aktualni stav)
% Vystup: bezpecna       - seznam pozic [i, j], ktere agent oznacil jako bezpecne
%         miny_nalezene  - seznam pozic [i, j], ktere agent oznacil jako miny (vlajky)
%
% Agent prochazi vsechna odkryta pole s cislem a aplikuje logicka pravidla:
% Pravidlo 1: cislo pole == pocet skrytych sousedu -> vsichni jsou miny
% Pravidlo 2: cislo pole == pocet vlajek -> ostatni skryti sousede jsou bezpecni
% Pravidlo 3: pokrocila inference - porovnani dvou sousednich odkrytych poli

    N = miny.N;
    M = miny.M;
    bezpecna = [];
    miny_nalezene = [];

    % Smery pro 8 sousedu
    smery = [-1,-1; -1,0; -1,1; 0,-1; 0,1; 1,-1; 1,0; 1,1];

    % Fixpoint smycka - opakuj dokud se neco meni
    zmena = true;
    while zmena
        zmena = false;

        % Prochazeni vsech odkrytych poli s cislem > 0
        for i = 1:N
            for j = 1:M
                % Preskocit pole ktera nejsou odkryta nebo maji hodnotu 0 nebo -1
                if ~miny.odkryto(i, j) || miny.pole(i, j) <= 0
                    continue;
                end

                cislo = miny.pole(i, j);

                % Najdi skryte sousedy a pocet vlajek
                skryti = [];
                pocet_vlajek = 0;

                for s = 1:size(smery, 1)
                    ni = i + smery(s, 1);
                    nj = j + smery(s, 2);

                    if ni >= 1 && ni <= N && nj >= 1 && nj <= M
                        if miny.vlajky(ni, nj)
                            pocet_vlajek = pocet_vlajek + 1;
                        elseif ~miny.odkryto(ni, nj) && ~miny.vlajky(ni, nj)
                            skryti = [skryti; ni, nj];
                        end
                    end
                end

                % Pravidlo 1: vsichni skryti sousede jsou miny
                % cislo - pocet_vlajek == pocet skrytych sousedu
                if ~isempty(skryti) && (cislo - pocet_vlajek) == size(skryti, 1)
                    for k = 1:size(skryti, 1)
                        si = skryti(k, 1);
                        sj = skryti(k, 2);
                        if ~miny.vlajky(si, sj)
                            miny.vlajky(si, sj) = true;
                            miny_nalezene = [miny_nalezene; si, sj];
                            zmena = true;
                        end
                    end
                end

                % Pravidlo 2: vsichni skryti sousede jsou bezpecni
                % cislo == pocet vlajek -> ostatni skryti sousede jsou bezpecni
                if cislo == pocet_vlajek && ~isempty(skryti)
                    for k = 1:size(skryti, 1)
                        si = skryti(k, 1);
                        sj = skryti(k, 2);
                        % Zkontrolovat zda uz neni v seznamu bezpecnych
                        uz_v_seznamu = false;
                        if ~isempty(bezpecna)
                            for b = 1:size(bezpecna, 1)
                                if bezpecna(b, 1) == si && bezpecna(b, 2) == sj
                                    uz_v_seznamu = true;
                                    break;
                                end
                            end
                        end
                        if ~uz_v_seznamu
                            bezpecna = [bezpecna; si, sj];
                            zmena = true;
                        end
                    end
                end
            end
        end

        % Pravidlo 3: pokrocila inference
        % Porovnani dvou sousednich odkrytych poli sdilicich skryte sousedy
        for i = 1:N
            for j = 1:M
                if ~miny.odkryto(i, j) || miny.pole(i, j) <= 0
                    continue;
                end

                cislo1 = miny.pole(i, j);
                % Spocitat zbyvajici miny a skryte sousedy pro pole 1
                vlajky1 = 0;
                skryti1 = [];
                for s = 1:size(smery, 1)
                    ni = i + smery(s, 1);
                    nj = j + smery(s, 2);
                    if ni >= 1 && ni <= N && nj >= 1 && nj <= M
                        if miny.vlajky(ni, nj)
                            vlajky1 = vlajky1 + 1;
                        elseif ~miny.odkryto(ni, nj)
                            skryti1 = [skryti1; ni, nj];
                        end
                    end
                end
                zbyva1 = cislo1 - vlajky1;

                % Porovnani se sousednimi odkrytymi poli
                for s = 1:size(smery, 1)
                    ni2 = i + smery(s, 1);
                    nj2 = j + smery(s, 2);
                    if ni2 < 1 || ni2 > N || nj2 < 1 || nj2 > M
                        continue;
                    end
                    if ~miny.odkryto(ni2, nj2) || miny.pole(ni2, nj2) <= 0
                        continue;
                    end

                    cislo2 = miny.pole(ni2, nj2);
                    vlajky2 = 0;
                    skryti2 = [];
                    for s2 = 1:size(smery, 1)
                        ni3 = ni2 + smery(s2, 1);
                        nj3 = nj2 + smery(s2, 2);
                        if ni3 >= 1 && ni3 <= N && nj3 >= 1 && nj3 <= M
                            if miny.vlajky(ni3, nj3)
                                vlajky2 = vlajky2 + 1;
                            elseif ~miny.odkryto(ni3, nj3)
                                skryti2 = [skryti2; ni3, nj3];
                            end
                        end
                    end
                    zbyva2 = cislo2 - vlajky2;

                    % Najdi sdilene skryte sousedy
                    if isempty(skryti1) || isempty(skryti2)
                        continue;
                    end

                    sdilene = [];
                    jen_v1 = [];
                    for k1 = 1:size(skryti1, 1)
                        nalezeno_sd = false;
                        for k2 = 1:size(skryti2, 1)
                            if skryti1(k1,1) == skryti2(k2,1) && skryti1(k1,2) == skryti2(k2,2)
                                nalezeno_sd = true;
                                break;
                            end
                        end
                        if nalezeno_sd
                            sdilene = [sdilene; skryti1(k1,:)];
                        else
                            jen_v1 = [jen_v1; skryti1(k1,:)];
                        end
                    end

                    % Pokud zbyva1 - zbyva2 == pocet jen_v1 -> jen_v1 jsou miny
                    if ~isempty(jen_v1) && (zbyva1 - zbyva2) == size(jen_v1, 1)
                        for k = 1:size(jen_v1, 1)
                            si = jen_v1(k, 1);
                            sj = jen_v1(k, 2);
                            if ~miny.vlajky(si, sj)
                                miny.vlajky(si, sj) = true;
                                miny_nalezene = [miny_nalezene; si, sj];
                                zmena = true;
                            end
                        end
                    end

                    % Pokud zbyva1 == zbyva2 a sdilene == skryti1
                    % -> jen_v2 (sousede pole 2 co nejsou v 1) jsou bezpecne
                    if zbyva1 == zbyva2 && size(sdilene, 1) == size(skryti1, 1)
                        for k2 = 1:size(skryti2, 1)
                            je_sdileny = false;
                            for ks = 1:size(sdilene, 1)
                                if skryti2(k2,1) == sdilene(ks,1) && skryti2(k2,2) == sdilene(ks,2)
                                    je_sdileny = true;
                                    break;
                                end
                            end
                            if ~je_sdileny
                                si = skryti2(k2, 1);
                                sj = skryti2(k2, 2);
                                uz_v_seznamu = false;
                                if ~isempty(bezpecna)
                                    for b = 1:size(bezpecna, 1)
                                        if bezpecna(b,1) == si && bezpecna(b,2) == sj
                                            uz_v_seznamu = true;
                                            break;
                                        end
                                    end
                                end
                                if ~uz_v_seznamu
                                    bezpecna = [bezpecna; si, sj];
                                    zmena = true;
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    % Odstranit duplicity z bezpecna
    if ~isempty(bezpecna)
        bezpecna = unique(bezpecna, 'rows');
    end
    if ~isempty(miny_nalezene)
        miny_nalezene = unique(miny_nalezene, 'rows');
    end
end
