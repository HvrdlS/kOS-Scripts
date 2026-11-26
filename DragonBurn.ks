clearscreen.
main().

function burnparameters {
    parameter TargetAp1, apo, maneuvertime.
    set smja to (apo + TargetAp1) / 2.
    set targetvel to sqrt(body:mu*((2/apo)-(1/smja))).
    set apvel to velocityat(ship, maneuvertime):orbit:mag.
    set needvel to targetvel - apvel.
    set nd to node(maneuvertime, 0, 0, needvel).
    add nd.
}

function main {
    set missionstatus to "Awaiting for next insertion".
    set burnnumber to 1.
    set steeringManager:maxstoppingtime to 0.05.
    lock steering to lookdirup(vcrs(up:vector, velocity:orbit), up:vector).
    printing().
    until vang(ship:facing:vector, vcrs(up:vector, velocity:orbit))<0.25 {
        printing().
    }

    until burnnumber = 0 {
        if burnnumber = 1 {
            set maneuvertime to time:seconds + eta:periapsis.
            set apo to ship:body:altitudeOf(positionAt(ship,maneuvertime))+body:radius.
            set TargetAp1 to ship:periapsis + body:radius.
        }

        burnparameters(TargetAp1, apo, maneuvertime).
        burn_exec().
        set burnnumber to burnnumber - 1.
        set missionstatus to "Draco Cutoff".
        lock steering to lookdirup(vcrs(up:vector, velocity:orbit), up:vector).
    }
}

function DracoThrust {
    if ship:control:fore = 0 {
        set ship:control:fore to -1.
        lock accvec to ship:sensors:acc - ship:sensors:grav.
        lock accel to accvec:mag.
        wait 0.5.
        set rcsthrust to accel*ship:mass.
        set ship:control:fore to 0.
        return rcsthrust.
    } else {
        lock accvec to ship:sensors:acc - ship:sensors:grav.
        lock accel to accvec:mag.
        lock rcsthrust to accel*ship:mass*ship:control:fore.
        return rcsthrust.
    }
}

function burn_exec {
    set max_acc to DracoThrust()/ship:mass.
    set burn_duration to nd:deltav:mag / max_acc.
    printing().
    until nd:eta <= (burn_duration / 2 + 120) {
        printing().
    }
    
    set missionstatus to "120 seconds till Draco Activation, aligning with node".
    set np to nd:deltav.
    lock steering to -np.
    until vang(np, ship:facing:vector) < 0.5 {
        printing().
    }

    set missionstatus to "Vehicle is aligned with node, awaiting for Draco Activation".
    until nd:eta <= (burn_duration / 2) {
        printing().
    }

    set missionstatus to "Draco Activation".
    set ship:control:fore to -1.
    set done to False.
    set dv0 to nd:deltav.
    until done
    {
        set apvel to ship:velocity:orbit:mag.
        set needvel to targetvel - apvel.
        set max_acc to DracoThrust()/ship:mass.
        set burn_duration to needvel / max_acc.
        printing().
        if vdot(dv0, nd:deltav) < 0
        {
            print "Burn has been ended, dv " + nd:deltav:mag + "m/s".
            set ship:control:fore to 0.
            break.
        }

        if nd:deltav:mag < 0.1
        {
            print "Finishing burn, dv " + nd:deltav:mag + "m/s".
            wait until vdot(dv0, nd:deltav) < 0.5.
            set ship:control:fore to 0.
            print "Burn has been ended, dv " + nd:deltav:mag + "m/s".
            set done to True.
        }
    }

    set ship:control:pilotmainthrottle to 0.
    unlock steering.
    unlock throttle.
    remove nd.
}


function printing {
  clearscreen.
  print "Mission status: " + missionstatus.
  print "Burns left: " + burnnumber.
  if defined burn_duration {
    print "T-: " + round(abs(maneuvertime-time:seconds),1) + " Seconds".
    print "Burn duration: " + abs(burn_duration) + "s".
    print "Initial velocity: " + apvel + " M/S".
    print "Final velocity: " + targetvel + " M/S".
    print "DeltaV: " + abs(needvel) + " M/S".
  }

  print "Press 10 to abort current program".
}