clearscreen.
set tpl to time:seconds - n.
printing().
main().

function burnparameters {
    parameter TargetAp1, apo, maneuvertime.
    set smja to (apo + TargetAp1) / 2.
    set targetvel to sqrt(((2*body:mu)/apo)+Vtransfer^2).
    set apvel to velocityat(ship, maneuvertime):orbit:mag.
    set needvel to targetvel - apvel.
    set nd to node(maneuvertime, 0, 0, needvel).
    add nd.
    optimizator().
}


function ejectioncalc {
    local ShipKer is ship:position-body:position.
    local bodyvel is ship:body:obt:velocity:orbit.
    local orbitnormal is vcrs(ShipKer:normalized,ship:velocity:orbit:normalized).
    local x is vdot(bodyvel:normalized, ShipKer:normalized).
    local y is vdot(orbitnormal, vcrs(bodyvel:normalized,ShipKer:normalized)).
    local angle is arctan2(y,x).
    if angle < 0 { set angle to angle + 360. }
    return angle.
}


function phaseanglecalc {
    parameter targetang.
    local angerror is targetang-ejectioncalc().
    if angerror < 0 { set angerror to 360+angerror. }
    local targetanomaly is angerror+orbit:trueanomaly.
    if targetanomaly < 0 { set targetanomaly to targetanomaly + 360. }
    if targetanomaly >= 360 { set targetanomaly to targetanomaly - 360. }

    local targetanomalyrad is targetanomaly*constant:degtorad.
    local targetecc is 2 * arctan2(sqrt(1-orbit:eccentricity)*sin(targetanomalyrad/2),  sqrt(1+orbit:eccentricity) * cos(targetanomalyrad/2)).
    local targetmean is targetecc - orbit:eccentricity*sin(targetecc*constant:radtodeg).

    local currentanomalyrad is orbit:trueanomaly*constant:degtorad.
    local currentecc is 2 * arctan2(sqrt(1-orbit:eccentricity)*sin(currentanomalyrad/2), sqrt(1+orbit:eccentricity) * cos(currentanomalyrad/2)).
    local currentmean is currentecc - orbit:eccentricity*sin(currentecc*constant:radtodeg).

    local meandif is targetmean-currentmean.
    if meandif < 0 { set meandif to meandif + (2*constant:pi). }
    local etatime is (meandif/(2*constant:pi))*orbit:period.
    return etatime.
}


function encountercheck {
    if nd:orbit:hasnextpatch {
        if nd:orbit:nextpatch:hasnextpatch {
            if nd:orbit:nextpatch:nextpatch:body = targetbody {
                return true.
            }
        }
    }

    return false.
}


function optimizator {
    set step to 5.
    set iterations to 0.
    until encountercheck() or iterations >= 500 {
        set needvel to needvel + step.
        set nd:prograde to nd:prograde+step.
        set iterations to iterations+1.
        wait 0.1.
        encountercheck().
    }

    set needvel to needvel+step.
}

function main {
    set missionstatus to "Awaiting for next burn, T+: " + round(tpl,1) + " Seconds".
    set targetbody to Jool. /// choose the target body
    set targetang to 235.
    set burnnumber to 1.
    lock steering to srfprograde.
    until vang(ship:facing:vector, ship:velocity:surface)<0.25 {
        printing().
    }

    wait 3.
    set ship:control:top to 1.
    wait 1.
    set ship:control:top to 0.
    until burnnumber = 0 {
        if burnnumber = 1 {
            set maneuvertime to time:seconds + phaseanglecalc(targetang).
            set apo to ship:body:altitudeOf(positionAt(ship,maneuvertime))+body:radius.
            set KerbinR to body:orbit:semimajoraxis.
            set BodyR to targetbody:orbit:semimajoraxis.
            set TargetAp1 to targetbody:orbit:semimajoraxis.
            set Vtransfer to sqrt(Sun:mu*((2/KerbinR)-(2/(KerbinR+BodyR))))-sqrt(Sun:mu/KerbinR).
            set payloaddeploy to 1.
        }

        burnparameters(TargetAp1, apo, maneuvertime).
        burn_exec().
        set burnnumber to burnnumber - 1.
        set missionstatus to "SECO, T+ " + round(tpl,1) + " Seconds".
        if burnnumber > 0 {
            set ship:control:top to 1.
            wait 1.
            set ship:control:top to 0.
        }
    }
}


function burn_exec {
    set max_acc to ship:maxthrust/ship:mass.
    set burn_duration to nd:deltav:mag / max_acc.
    lock steering to prograde.
    printing().
    until nd:eta <= (burn_duration / 2 + 60) {
        printing().
    }
    
    set missionstatus to "60 seconds till SES, aligning with node, T+ " + round(tpl,1) + " Seconds".
    set np to nd:deltav.
    lock steering to np.
    until vang(np, ship:facing:vector) < 0.5 {
        printing().
    }

    set missionstatus to "Vehicle is aligned with node, awaiting for SES, T+ " + round(tpl,1) + " Seconds".
    until nd:eta <= (burn_duration / 2 + 10) {
        printing().
    }

    set missionstatus to "10 seconds till SES, RCS is pushing fuel to engiens, T+ " + round(tpl,1) + " Seconds".
    set ship:control:fore to 1.
    until nd:eta <= (burn_duration / 2) {
        printing().
    }

    set missionstatus to "SES, T+ " + round(tpl,1) + " Seconds".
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
  print "Burns left: " + burnnumber.
  print "T: " + abs(tpl) + " Seconds".
  if defined burn_duration {
    print "Burn duration: " + burn_duration + "s".
    print "Initial velocity: " + apvel + " M/S".
    print "Final velocity: " + targetvel + " M/S".
    print "DeltaV: " + needvel + " M/S".
  }

  print "Press 10 to abort current program".
}