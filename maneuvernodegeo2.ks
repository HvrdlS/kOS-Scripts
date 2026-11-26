clearscreen.
set tpl to time:seconds - n.
b1().

function b1 {
    set missionstatus to "Awaiting for second burn, T+: " + round(tpl,1) + " Seconds".
    set TargetAp1 to 30000000 + body:radius.
    set maneuvertime to time:seconds + 330.
    set apo to ship:body:altitudeOf(positionAt(ship,maneuvertime))+body:radius.
    set smja to (apo + TargetAp1) / 2.
    set targetvel to sqrt(body:mu*((2/apo)-(1/smja))).
    set apvel to velocityat(ship, maneuvertime):orbit:mag.
    set needvel to targetvel - apvel.
    set nd to node(maneuvertime, 0, 0, needvel).
    add nd.
    set steeringmanager:maxstoppingtime to 0.02.
    burn_exec().
    set missionstatus to "SECO-3, T+ " + round(tpl,1) + " Seconds".
}


function burn_exec {
    set max_acc to ship:maxthrust/ship:mass.
    set burn_duration to nd:deltav:mag / max_acc.
    lock steering to prograde.
    until vang(ship:facing:vector, ship:velocity:orbit)<1 {
      printing().
    }

    unlock steering.
    set ship:control:starboard to 1.
    wait 1.
    set ship:control:starboard to 0.
    printing().
    until nd:eta <= (burn_duration / 2 + 60) {
        printing().
    }
    
    set missionstatus to "60 seconds till SES-3, aligning with node, T+ " + round(tpl,1) + " Seconds".
    set np to nd:deltav.
    lock steering to np.
    until vang(np, ship:facing:vector) < 0.5 {
        printing().
    }

    set missionstatus to "Vehicle is aligned with node, awaiting for SES-3, T+ " + round(tpl,1) + " Seconds".
    until nd:eta <= (burn_duration / 2 + 10) {
        printing().
    }

    set missionstatus to "10 seconds till SES-3, RCS is pushing fuel to engiens, T+ " + round(tpl,1) + " Seconds".
    set ship:control:fore to 1.
    until nd:eta <= (burn_duration / 2) {
        printing().
    }

    set missionstatus to "SES-3, T+ " + round(tpl,1) + " Seconds".
    set ship:control:fore to 0.
    set done to False.
    set dv0 to nd:deltav.
    until done
    {
        set apvel to ship:velocity:orbit:mag.
        set needvel to targetvel - apvel.
        set max_acc to ship:maxthrust/ship:mass.
        set burn_duration to needvel / max_acc.
        lock throttle to min(nd:deltav:mag+0.1 / max_acc, 1).
        printing().
        if vdot(dv0, nd:deltav) < 0
        {
            print "Burn has been ended, dv " + nd:deltav:mag + "m/s".
            lock throttle to 0.
            break.
        }

        if nd:deltav:mag < 0.1
        {
            print "Finishing burn, dv " + nd:deltav:mag + "m/s".
            wait until vdot(dv0, nd:deltav) < 0.5.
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
  print "Burn duration: " + burn_duration + "s".
  print "Initial velocity: " + apvel + " M/S".
  print "Final velocity: " + targetvel + " M/S".
  print "DeltaV: " + needvel + " M/S".
  print "Press 10 to abort current program".
}