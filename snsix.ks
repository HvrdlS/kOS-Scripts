clearscreen.
on ag10 {
    aborttest().
}

prep().
fuel().
hop().
detanking().


function prep {
    on ag10 {
       aborttest().
    }  

    print "Welcome to Starship Test Software V4!".
    wait 2.
    print "Running hardware, preparings for software...".
    wait 5.
    set teststatus to "Preparations".
    wait until teststatus = "Preparations".
    wait 1.
    set goal to "75M Hop".
    set h to alt:radar.
    lock altit to alt:radar-h.
    lock myvel to ship:velocity:surface:mag.
    lock g to constant:g * body:mass / body:radius^2.
    lock maxDecel to (ship:availablethrust / ship:mass) - g.	
    lock stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
    lock idealThrottle to stopDist / altit.		
    lock impactTime to altit / abs(ship:verticalspeed).
    set targetalt to 75+altit.
    set landingZone to latlng(-5.4655,-84.0333).
    lock steering to heading(0,90).
    set eng to ship:partstagged("Vector1")[0].
    eng:activate.
    print "Goal: " + goal.
    print "Press 9".
    wait 1.
    wait until ag9.
    set now to time:seconds.
    lock testtime to time:seconds - now.
    wait 1.
    toggle ag9.
    set teststatus to "Fueling".
    print "Go for test".
}

function fuel {
    on ag10 {
       aborttest().
    }  

    print "Beginning fueling".
    wait 1.
    print "Awaiting for fueling end, press 9 to end".
    until ag9 {
        printing().
    }

    set teststatus to goal + " preparing".
    wait 1.
    toggle ag2.
    toggle ag1.
    wait 1.
    toggle ag9.
    print "Fueling finished, press 9".
    toggle ag2.
    toggle ag1.
    toggle ag3.
    wait 1.
    until ag9 {
        printing().
    }

    set teststatus to goal + " go".
    toggle ag3.
    wait 5.
}

function hop {
    on ag10 {
       aborttest().
    }  

    set maxthr to ship:maxthrust.
    set g to body:mu/(body:radius)^2.
    set twr to ship:mass * g / ship:maxthrust.
    lock curthr to eng:thrust.
    toggle ag3.
    wait 1.
    rcs on.
    sas off.
    lock throttle to 0.1.
    wait 1.
    set n to time:seconds.
    lock t to time:seconds - n.
    eng:activate.
    lock throttle to min(1, t/3).
    print "Test began".
    lock steering to up + r(-0.5,-0.8,180).
    toggle ag3.
    wait until altit>4.
    lock steering to up + r(steerpitch1(),steeryaw1(),180).
    set l to 1.
    lock latoff to (landingZone:lat-addons:tr:impactpos:lat)*10472.
    lock lngoff to (landingZone:lng-addons:tr:impactpos:lng)*10472.
    until ship:verticalspeed > 5.05 {
        hopprinting().
        print p.
    }

    lock throttle to twr * 0.992.
    lock steering to up + r(steerpitch1(),steeryaw1(),180).
    until altit > targetalt-5 { 
        hopprinting().
    }

    lock throttle to twr*0.88.
    lock steering to up + r(0,0,180).
    until ship:verticalspeed<0.1 {
        hopprinting().
    }

    lock throttle to twr*0.992.
    lock steering to up + r(0,0,0).
    wait 2.
    set l to 2.
    lock throttle to twr * 0.9.
    lock steering to up + r(steerpitch2(),steeryaw2(),0).
    until ship:verticalspeed < -3.05 {
        hopprinting().
    }

    toggle gear.
    lock throttle to twr * 0.992.
    until altit < stopDist+0.5 {
        hopprinting().
    }

    lock steering to up + r(0,0,0).
    lock throttle to idealThrottle. 
    until altit < 0.7 {
        hopprinting().
    }
    
    set latoff to 0.
    set lngoff to 0.
    lock throttle to 0.1.
    print "Test completed".
    wait 3.5.
    lock throttle to 0.
    eng:shutdown.
    set teststatus to "Completed".
    detanking().
}

function hopprinting {
    clearscreen.
    set twr to ship:mass * g / ship:availablethrust.
    print "Test lenght: " + t + " Seconds".
    print "Current throttle: " + curthr + "kn".
    print "Maximum throttle: " + maxthr + "kn".
    if l=1 {
      steeryaw1().
      steerpitch1().
    } else if l=2 {
      steeryaw2().
      steerpitch2().
    }

    print latoff.
    print lngoff.
    log t + ";" + maxthr + ";" + curthr + ";" + altit + ";" + latoff + ";" + p + ";" + y to starhopper75hop.txt.
}

function detanking {
    print "Test status: " + teststatus.
    ag2 on.
    ag3 on.
    ag1 on.
    wait 1.
    toggle ag9.
    unlock steering.
    unlock throttle.
    wait 300.
    toggle ag1.
    print 3/0.
}

function printing {
    clearscreen.
    print "Time from test beginning: " + testtime + " Seconds".
    print "Test status: " + teststatus.
    print "Goal: " + goal.
    print "Time(KSC): " + time:clock.
    wait 0.1.
}

function aborttest {
    lock latoff to 0.
    lock lngoff to 0.
    print "Abort".
    eng:shutdown.
    lock throttle to 0.
    wait 1.
    unlock throttle.
    unlock steering.
    wait 1.
    set teststatus to "Detanking".
    detanking().
}

function steeryaw1 {
    wait 0.
    set pid to pidloop(0.01, 10, 0.06, -1.5,1.5).
    set pid:setpoint to 0.
    set ang to pid:update(time:seconds,lngoff).
    if ang < 0 {
        set y to abs(ang).
    } else if ang > 0 {
        set y to -ang.
    }

    return y.
}

function steeryaw2 {
    wait 0.
    set pid to pidloop(0.7, 3, 3, -6,6).
    set pid:setpoint to 0.
    set ang to pid:update(time:seconds,lngoff).
    if ang < 0 {
        set y to ang.
    } else if ang > 0 {
        set y to ang.
    }

    return y.
}

function steerpitch1 {
    wait 0.
    set pid to pidloop(0.01, 10, 0.06, -1.5,1.5).
    set pid:setpoint to 0.
    set pit to pid:update(time:seconds,latoff).
    if pit < 0 {
        set p to abs(pit).
    } else if pit > 0 {
        set p to -pit.
    }

    return p.
}

function steerpitch2 {
    wait 0.
    set pid to pidloop(0.3, 0.5, 5, -6, 6).
    set pid:setpoint to 0.
    set pit to pid:update(time:seconds,latoff).
    if pit < 0 {
        set p to pit.
    } else if pit > 0 {
        set p to pit.
    }

    return p.
}