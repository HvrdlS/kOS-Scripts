//Settings
clearscreen.
set TargetAp to 255000.
set Azimuth to 185.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set AfterStageSteer to heading(Azimuth,60).
set startsteer to heading(90,90).
set PitchKickAngle to heading(Azimuth,85).
lock gravityturn to max(61, 90 * (1 - ship:altitude / 50000)).
set PitchKickAlt to 210.
set GravityTurnAlt to 1560.
set sec to 35.
set min to 4.
set hour to 5.
set clock to "05:04:35".
set rm to 1.
print "Running hardware...".
wait 5.
set n to time:seconds + ((min-time:minute)*60)+(sec-time:second).
lock t to (n - time:seconds)+10.
lock rclock to time:clock.
until rclock >= clock and rclock <= clock {
  clearscreen.
  print "Left: " + t + " Seconds".
  wait 0.1.
}

set done to False.
until false {
    //Liftoff
    clearscreen.
    print "Countdown initiated".
    wait 0.
    lock steering to startsteer.
    sas off.
    wait 4.
    stage.
    print "Water Deluge System Activated!".
    wait 3.
    stage.
    lock throttle to 0.01.
    wait 1.
    set now to time:seconds.
    lock t to time:seconds - now.
    lock throttle to min(1, t/2).
    print "Ignition!".
    wait 2.
    stage.
    print "Liftoff!".
    set rm to 2.
    wait 0.

    //Ascent
    wait 0.
    if rm = 2 {
        wait until ship:altitude > PitchKickAlt - 100.
        lock steering to heading(Azimuth, 90).
        
        wait until ship:altitude > PitchKickAlt.
        lock steering to PitchKickAngle.
        print "PitchKick!".

        wait until ship:altitude > GravityTurnAlt.
        lock steering to heading(Azimuth, gravityturn).
        print "Gravity Turn".

        wait until ship:altitude > 2360.
        lock throttle to min(1.35*twr,1).

        wait until ship:altitude > 4760.
        lock throttle to min(2.15*twr,1).

        wait until ship:altitude > 6600.
        print "Max-Q".
        
        //Stage separation
        wait until ship:altitude > 32500.
        set now to time:seconds.
        lock t to time:seconds - now.
        set thr to throttle.
        lock throttle to max(0, thr-t/2).
        set ship:control:fore to 1.
        print "MECO".
        rcs on.
        wait 4.
        toggle ag2.
        wait 1.5.
        stage.
        wait 3.
        lock throttle to 0.05.
        stage.
        wait 1.
        lock throttle to 1.
        set ship:control:fore to 0.
        print "SES-1".
        lock steering to AfterStageSteer.
        wait 2.
        stage.

        //Continuing ascent
        wait until ship:apoapsis > 62000.
        lock steering to heading(Azimuth,25).

        //Fairing separation
        wait until ship:altitude > 58500.
        stage.
        print "Fairing Separation Confirmed!".
        lock throttle to 0.5.
        set rm to 3.
        wait 0.
    }

    //Making Apoapsis and then orbit
    wait 0.
    if rm = 3 {
        //Continuing Ascent
        wait until ship:apoapsis > 80000.
        lock steering to heading(Azimuth,10).

        wait until ship:apoapsis > 100000.
        lock steering to heading(Azimuth,5).

        wait until ship:apoapsis > 150000.
        lock steering to heading(Azimuth,-50).
        wait until ship:apoapsis > 200000.
        lock steering to heading(Azimuth,-70).

        wait until ship:apoapsis > TargetAp.
        lock throttle to 0.
        set ship:control:fore to -1.
        wait 1.5.
        set ship:control:fore to 0.
        set rm to 4.
    }

    if rm = 4 {
        switch to 0.
        run maneuvernodegeo.ks.
        set rm to 5.
    }

    if rm = 5 {
        switch to 0.
        run payloaddeploy.
    }
}