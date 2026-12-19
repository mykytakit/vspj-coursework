function akce = muj_agent(percepce)
    % Vstup: percepce.vidim_smeti, percepce.vidim_stenu
    if percepce.vidim_smeti
        akce = 'VYSAJ';
    elseif percepce.vidim_stenu
        akce = 'OTOC_VPRAVO';
    else
        akce = 'POHNI_SE';
    end
end