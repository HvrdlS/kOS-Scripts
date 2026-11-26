//Settings
clearscreen.
set TargetAp to 312500.
set Azimuth to 176.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set AfterStageSteer to heading(Azimuth,55).
set startsteer to heading(90,90).
set PitchKickAngle to heading(Azimuth,85).
lock gravityturn to max(40, 90 * (1 - ship:altitude / 50000)).
set PitchKickAlt to 250.
set GravityTurnAlt to 2560.
set rm to 1.
print "Running hardware...".
wait 5.
print "Press 0 for: GO for launch".
wait until ag10.
set done to False.
until false {
    //Liftoff
    print "Ready for launch".
    wait 0.
    lock steering to startsteer.
    sas off.
    wait 4.
    stage.
    print "Water Deluge System Activated!".
    wait 2.
    stage.
    lock throttle to 0.01.
    wait 1.
    set now to time:seconds.
    lock t to time:seconds - now.
    lock throttle to min(1, t/2).
    print "Ignition!".
    wait 3.
    stage.
    print "Liftoff!".
    set rm to 2.
    wait 0.

    //Ascent
    wait 0.
    if rm = 2 {
        wait until ship:altitude > PitchKickAlt - 150.
        lock steering to heading(Azimuth, 90).
        
        wait until ship:altitude > PitchKickAlt.
        lock steering to PitchKickAngle.
        print "PitchKick!".

        wait until ship:altitude > GravityTurnAlt.
        lock steering to heading(Azimuth, gravityturn).
        print "Gravity Turn".

        wait until ship:altitude > 3060.
        lock throttle to 1.35 * twr.

        wait until ship:altitude > 7560.
        print "Max-Q".
        lock throttle to 0.65.
        
        //Stage separation
        wait until ship:altitude > 46000.
        set now to time:seconds.
        lock t to time:seconds - now.
        lock throttle to max(0, 0.65-t/1).
        set ship:control:fore to 1.
        print "MECO".
        rcs on.
        wait 3.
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
        wait 5.
        stage.

        //Continuing ascent
        wait until ship:apoapsis > 65500.
        lock steering to heading(Azimuth,45).

        //Fairing separation
        wait until ship:altitude > 72000.
        stage.
        print "Fairing Separation Confirmed!".
        lock throttle to 0.88.
        set rm to 3.
        wait 0.

        //Continuing Ascent
        wait until ship:apoapsis > 150000.
        lock steering to heading(Azimuth, 0).
        lock throttle to 0.68.
    }

    //Making Apoapsis and then orbit
    wait 0.
    if rm = 3 {
       wait until ship:apoapsis > 210000.
       lock steering to heading(Azimuth, -35).
       lock throttle to 0.5.

       wait until ship:apoapsis > 270000.
       lock steering to heading(Azimuth, -50).

       wait until ship:apoapsis > TargetAp.
       lock throttle to 0.

       wait until ag8.
       stage.
       print "Grace deploy confirmed!".
       set rm to 4.
    }

    //Maneuver Node
    if rm = 4 {
      run maneuvernodei.
      set rm to 5.
    }

    //Payload deploying
    if rm = 5 {
      run payloaddeployi.
    }

    set done to True.
    break.
}