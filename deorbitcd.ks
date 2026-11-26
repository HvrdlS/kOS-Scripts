clearscreen.
settings().
deorbit().
noseconeclose().
reentry().


function settings {
    set missionstatus to "Ready for trunk separation, press 9 to separate".
    ag9 off.
    set noseconehinge to ship:partsdubbed("nosehinge")[0].
    set landingSite to latlng(-2, -69.5).
    set dlng to landingSite:lng + 180.
    if dlng > 180 { set dlng to dlng - 360. }.
    set steeringManager:maxstoppingtime to 0.05.
    set oldq to ship:q.
    set newq to ship:q.
    set shipLatlng to ship:geoposition.
    set droguealt to 2750.
    set mainalt to 1000.
    set aoa to 10.
    rcs on.
    sas off.
    lock steering to prograde.
}

function nodecalc {
    local argofper is orbit:argumentofperiapsis.
    local truean is orbit:trueanomaly.
    local v_AN is mod((360-argofper),360).
    local v_DN is mod((180-argofper),360).
    set dAN to mod(v_AN-truean+360,360).
    set dDN to mod(v_DN-truean+360,360).
    if dAN > dDN { return dDN. } else { return dAN. }
}


function deorbit {
    until ag9 {
        printing().
    }

    stage.
    set missionstatus to "Trunk has been separated, awaiting for targeted longitude for deorbit burn".
    until nodecalc() < 16 and abs(ship:geoposition:lng-dlng) < 30 {
        printing().
    }

    set missionstatus to "Starting deorbit".
    Steer().
    wait 1.
    lock steering to Steer().
    until vang(facing:vector, Steer())<5 {
        printing().
    }

    set ship:control:fore to -1.
    until addons:tr:hasimpact {
        printing().
    }
    
    wait 4.
    lock steering to srfprograde.
    set olderror to errorVector():mag.
    wait 0.1.
    set newerror to errorVector():mag.
    until newerror > olderror {
        printing().
        set ship:control:fore to -max(0.5, errorVector():mag/500000).
        set olderror to errorVector():mag.
        wait 0.1.
        set newerror to errorVector():mag.
    }

    set ship:control:fore to 0.
    set missionstatus to "Deorbit has ended".
    print "Final lngoff: " + lngoff + " Meters".
    print "Final latoff: " + latoff + " Meters".
    print "Final error: " + errorVector():mag + " Meters".
    wait 2.
}


function noseconeclose {
    ag9 off.
    set missionstatus to "Awaiting for command to close nosecone".
    until ag9 {
        printing().
    }

    set missionstatus to "Nosecone closing in progress, entry orientation is maintained".
    ag9 off.
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    wait 0.1.
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Traverse Rate", 1).
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -90).
    until noseconehinge:getmodule("ModuleRoboticServoHinge"):getfield("Current Angle") = -90 {
        printing().
    }

    set missionstatus to "Nosecone is closed, getting ready for entry".
    wait 3.
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    until altitude < 90000 {
        printing().
    }
    
    lock steering to srfretrograde.
    until vang(ship:facing:vector, -ship:velocity:surface) < 0.25 {
        printing().
    }

    print "Entry orientation is maintained".
    set steeringManager:maxstoppingtime to 1.
}


function reentry {
    until altitude < 70000 {
        printing().
    }

    set missionstatus to "We have entered the atmosphere".
    lock steering to SteerReentry().
    set oldq to ship:q.
    set newq to ship:q.
    until newq < oldq {
        printing().
        set oldq to ship:q.
        wait 0.1.
        set newq to ship:q.
    }

    set missionstatus to "Max-Q is passed, awaiting for drogue chutes deploy".
    set aoa to 30.
    until altitude < droguealt {
        printing().
    }

    stage.
    set missionstatus to "Drogue chutes are deployed, awaiting main chutes deployment".
    until altitude < mainalt {
        printing().
    }

    stage.
    wait 0.5.
    ag8 on.
    set missionstatus to "Main chutes are deployed, awaiting for splashdown".
    until ship:status = "Landed" or "Splashed" and ship:verticalspeed > -1 {
        printing().
    }

    set missionstatus to "Dragon is splashed down".
    rcs off.
    sas off.
    unlock steering.
    unlock throttle.
}


function abortofscript {
    clearscreen.
    print "Program aborted".
    shutdown.
}


function printing {
    clearscreen.
    set shipLatlng to ship:geoposition.
    set lngoff to 10472*(ImpactPosition():lng - landingSite:lng).
    set latoff to 10472*(ImpactPosition():lat - landingSite:lat).
    print "Mission Status: " + missionstatus.
    print "Current Longitude: " + round(shipLatlng:lng, 4) + " Degrees".
    print "Current Latitude: " + round(shipLatlng:lat, 4) + " Degrees".
    print "Target Longitude: " + landingSite:lng + " Degrees".
    print "Target Latitude: " + landingSite:lat + " Degrees".
    print "Impact Longitude: " + round(ImpactPosition:lng, 4) + " Degrees".
    print "Impact Latitude: " + round(ImpactPosition:lat, 4) + " Degrees".
    print "Impact Longitude Difference: " + round(lngoff, 1) + " Meters".
    print "Impact Latitude Difference: " + round(latoff, 1) + " Meters".
    print "Deorbit Longitude: " + round(dlng, 4) + " Degrees".
    print "Deorbit Difference: " + round(shipLatlng:lng-dlng, 4) + " Degrees".
    print "Drogue chutes deployment altitude: " + droguealt + " Meters".
    print "Main chutes deployment altitude: " + mainalt + " Meters".
    print "True anomaly till AD/DN node: " + round(nodecalc(),2) + " Degrees".
    print "Q: " + round(ship:q*constant:atmtokpa,3) + "kP".
    if addons:tr:hasimpact {
        print "Error, (M)" + round(errorVector():mag,1).
    }

    print "Press 10 to abort current program".
}

function Steer {
    set result to -velocity:orbit - errorVector().
    return vxcl(up:vector,result).
}

function SteerReentry {
    set result to -velocity:surface + errorVector().
    if vang(result, -velocity:surface) > aoa
    {
        set result to -velocity:surface:normalized + tan(aoa)*errorVector():normalized.
    }

    return lookdirup(result, ship:facing:topvector).
}

function errorVector {
    return ImpactPosition:position - landingSite:position.
}


function ImpactPosition {
    if addons:tr:hasimpact { 
        return addons:tr:impactpos.
    } else {
        return ship:geoposition.
    }
}