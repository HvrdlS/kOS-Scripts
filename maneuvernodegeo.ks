clearscreen.
parameter TargetAp, TargetPe, maneuvertime.
set tpl to time:seconds - n.
printing().
main().

function burnparameters {
    parameter TargetAp, TargetPe, maneuvertime.
    if TargetPe = 0 {
        set peri to ship:body:altitudeOf(positionAt(ship,maneuvertime)) + body:radius.
    } else {
        set peri to TargetPe + body:radius.
    }

    if TargetAp = 0 {
        set apo to peri.
    } else {
        set apo to TargetAp + body:radius.
    }

    set smja to (apo + peri) / 2.
    set targetvel to sqrt(body:mu*((2/peri)-(1/smja))).
    set apvel to velocityat(ship,maneuvertime):orbit:mag.
    set needvel to targetvel - apvel.

    set nd to node(maneuvertime, 0, 0, needvel).
    add nd.
}

function main {
    set missionstatus to "Awaiting for burn, T+: " + round(tpl,1) + " Seconds".
    set steeringManager:maxstoppingtime to 0.05.
    lock steering to srfprograde.

    until vang(ship:facing:vector, ship:velocity:surface)<0.25 {
        printing().
    }

    wait 3.
    set ship:control:top to 1.
    wait 1.
    set ship:control:top to 0.

    burnparameters(TargetAp, TargetPe, maneuvertime).
    burn_exec().

    set missionstatus to "SECO, T+ " + round(tpl,1) + " Seconds".
    printing().
}


function burn_exec {
    set max_acc to ship:maxthrust/ship:mass.
    set burn_duration to nd:deltav:mag / max_acc.

    lock steering to prograde.
    printing().

    until nd:eta <= (burn_duration / 2 + 60) {
        printing().
    }

    set missionstatus to "60 seconds till SES, aligning with node, T+: " + round(tpl,1) + " Seconds".

    set np to nd:deltav.
    lock steering to np.

    until vang(np, ship:facing:vector) < 0.5 {
        printing().
    }

    set missionstatus to "Vehicle is aligned with node, awaiting for SES, T+: " + round(tpl,1) + " Seconds".

    until nd:eta <= (burn_duration / 2 + 10) {
        printing().
    }

    set missionstatus to "10 seconds till SES, RCS is pushing fuel to engines, T+: " + round(tpl,1) + " Seconds".

    set ship:control:fore to 1.

    until nd:eta <= (burn_duration / 2) {
        printing().
    }

    set missionstatus to "SES, T+: " + round(tpl,1) + " Seconds".
    set ship:control:fore to 0.

    set done to False.
    set dv0 to nd:deltav.

    until done {
        set apvel to ship:velocity:orbit:mag.
        set needvel to targetvel - apvel.
        set max_acc to ship:maxthrust/ship:mass.

        lock throttle to min((nd:deltav:mag + 0.1) / max_acc, 1).

        printing().

        if vdot(dv0, nd:deltav) < 0 {
            print "Burn has been ended, dv " + nd:deltav:mag + "m/s".
            lock throttle to 0.
            set done to True.
        }

        if nd:deltav:mag < 0.1 and not done {
            print "Finishing burn, dv " + nd:deltav:mag + "m/s".
            wait until vdot(dv0, nd:deltav) < 0.
            lock throttle to 0.
            print "Burn has been ended, dv " + nd:deltav:mag + "m/s".
            set done to True.
        }
    }

    set ship:control:fore to -1.
    wait 1.
    set ship:control:fore to 0.
    set ship:control:pilotmainthrottle to 0.

    unlock steering.
    unlock throttle.
    remove nd.
}


function printing {
    clearscreen.
    set tpl to time:seconds - n.

    print "Mission status: " + missionstatus.
    print "T: " + abs(tpl) + " Seconds".

    if defined burn_duration {
        print "Burn duration: " + burn_duration + "s".
        print "Initial velocity: " + apvel + " M/S".
        print "Final velocity: " + targetvel + " M/S".
        print "DeltaV: " + needvel + " M/S".
    }

    print "Press 10 to abort current program".
}
