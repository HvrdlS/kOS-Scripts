set landingZone to latlng(-0.272119025614417,-74.4581605144833).



set entryBurnAlt to 30000.
set entryBurnShutdown to -300.
set boosterHeight to 32.
set firstFlight to true. 
set aoa to 20.
set errorScaling to 1.
set steeringManager:maxstoppingtime to 7.5.

set engList to ship:partstagged("marlin").
for eng in engList { set eng:thrustlimit to 100. }

set entryBurnAOA to -2. 
set postEntryBurnAOA to 17. 
set tenKilometerAOA to 3. 
set fiveKilometerAOA to 9. 



function getImpact {
    if addons:tr:hasimpact {
        return addons:tr:impactpos.
    }
    
    return ship:geoPosition.
}

function longitudeFunc {
    return getImpact():lng - landingZone:lng.
}

function latitudeFunc {
    return getImpact():lat - landingZone:lat.
}

function positioningFunc {
    return getImpact():position - landingZone:position.
}

function boosterGuidance {
    local errorVector is positioningFunc().
    local velVector is -ship:velocity:surface.
    local result is velVector + errorVector * errorScaling.

    if vAng(result, velVector) > aoa {
        set result to velVector:normalized + tan(aoa) * errorVector:normalized.
    }

    return lookDirUp(result, facing:topvector).
}


rcs on.
lock steering to srfRetrograde.

wait until verticalSpeed < -1.
    brakes on.



wait until ship:altitude < entryBurnAlt.
lock steering to boosterGuidance().
set aoa to entryBurnAOA.
    lock throttle to 1.
    
    
    if firstFlight = true {
        toggle ag2.
    }
    rcs off.

wait until ship:verticalspeed > entryBurnShutdown.
    lock throttle to 0.
    set aoa to postEntryBurnAOA.
    toggle ag1.
    set engList to ship:partstagged("marlin").
for eng in engList { set eng:thrustlimit to 100. }
    rcs on.
    steeringManager:resettodefault().
    lock steering to boosterGuidance().



if alt:radar = 10000 {
    set aoa to tenKilometerAOA.
}   lock steering to boosterGuidance().

if alt:radar = 5000 {
    set aoa to fiveKilometerAOA.
}   lock steering to boosterGuidance().


Wait until ship:altitude < 4600.
landingBurn().
function landingBurn {
    local g is body:mu / (body:radius + altitude) ^ 2.

    local t is missionTime + 0.1.
    local speed is airspeed.
    local gSurf is body:mu / body:radius ^ 2.

    local aNet is g.
    local prevQ is ship:q.

    set runmode to 1.

    until verticalSpeed > -0.01 {
        lock steering to boosterGuidance().

        

        if throttle > 0 {
            lock steering to boosterGuidance().
            set aoa to -4.
        }
        
        if alt:radar < 250 and throttle > 0 {
            lock steering to boosterGuidance().
            set aoa to -3.
        }
        if alt:radar < 600 {
            set aoa to -1.
        }
        
        if alt:radar < 125 {
            gear on.
            set aoa to -0.25.
            lock steering to up.
        }

        if missionTime - t > 0.1 {
            set g to body:mu / (body:radius + altitude) ^ 2.
            set aNet to (aNet + (airspeed - speed) / (missionTime - t) + throttle * maxThrust / ship:mass) / 2.
            set speed to airspeed.
            set t to missionTime.

            if prevQ > ship:q {
                set aNet to g.
            }

            set prevQ to ship:q.
        }

        if runmode = 1 {
            local aEst is (aNet - g) * 0.2 + gSurf.
            local a is maxThrust / ship:mass - aEst.
            local stopDist is (airspeed - 1) ^ 2 / (2 * a).

            if stopDist >= (alt:radar - boosterHeight) {
                set runmode to 2.
            }
        }

        if runmode = 2 {
            local targetAlt is (alt:radar - boosterHeight).

            local a is (airspeed - 1) ^ 2 / (2 * targetAlt).
            local thrust is (a + gSurf) * ship:mass.

            lock throttle to thrust / (maxThrust + 0.001).

            if throttle < 0.9 and alt:radar > 3000 {
                lock steering to boosterGuidance().
                lock throttle to 0.
                set runmode to 1.
            }
        }
    }

    wait until verticalSpeed > -0.
    lock throttle to 0.3.
    wait 0.5.
        lock throttle to 0.
        lock steering to up.
        wait 10.
        brakes off.
        shutdown.
}





