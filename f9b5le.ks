//Settings
clearscreen.
set Azimuth to 90.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set startsteer to heading(90,90).
set PitchKickAngle to heading(Azimuth,85).
lock gravityturn to max(45, 90 * (1 - ship:altitude / 50000)).
set PitchKickAlt to 110.
set GravityTurnAlt to 1560.
set sec to 20.
set min to 07.
set hour to 5.
set clock to "05:07:20".
set rm to 1.
print "Running hardware...".
wait 5.
set n to time:seconds + (abs(hour-time:hour)*3600)+((min-time:minute)*60)+(sec-time:second).
lock t to (n - time:seconds)+10.
lock rclock to time:clock.
until rclock >= clock and rclock <= clock {
  clearscreen.
  print "Left: " + t + " Seconds".
  wait 0.001.
}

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
    wait 3.
    stage.
    lock throttle to 0.01.
    wait 4.
    set now to time:seconds.
    lock t to time:seconds - now.
    lock throttle to min(1, t/2).
    print "Ignition!".
    wait 1.
    stage.
    print "Liftoff!!Go Crew Dragon!!!".
    set rm to 2.
    wait 0.

    //Ascent
    wait 0.
    if rm = 2 {        
        wait until ship:altitude > PitchKickAlt.
        lock steering to PitchKickAngle.
        print "PitchKick!".

        wait until ship:altitude > GravityTurnAlt.
        lock steering to heading(Azimuth, gravityturn).
        print "Gravity Turn".

        wait until ship:altitude > 1950.
        lock throttle to 1.35 * twr.

        wait until ship:altitude > 4160.
        print "Max-Q".

        wait until ship:altitude > 5560.
        lock throttle to 0.6.
        
        //MECO and Dragon Escape
        wait until ship:altitude > 11000.
        set now to time:seconds.
        lock t to time:seconds - now.
        lock throttle to max(0, 0.57-t/2).
        wait 0.7.
        wait 0.05.
        print "MECO".
        rcs on.
        stage.
        wait 0.1.
        lock steering to heading(Azimuth, 85).
        lock throttle to 1.
        print "Dragon Escape Initiated".
       
        wait until ship:maxthrust < 0.01.
        print "Super Draco Engines Burnout".
        lock throttle to 0.
        print "Heading to apoapsis".
        lock steering to srfprograde.
        set rm to 3.
    }

    //Apoapsis and cargo trunk separation
    wait 0.
    if rm = 3 {

       wait until ship:altitude > ship:apoapsis-1500.
       stage.
       print "Cargo Trunk Separation".

       wait until ship:verticalspeed < 0.
       print "Apoapsis has reached".
       lock steering to srfretrograde.
       set rm to 4.
    }

    //Chutes deploying and splashdown
    if rm = 4 {
      wait until ship:altitude < 3000.
      stage.
      print "Drogue Chutes Deploy".

      wait until ship:altitude < 1000.
      stage.
      print "Main Chutes Deploy".
      wait 1.
      toggle ag8.
      unlock steering.

      wait until ship:status = "Splashed".
      print "Crew Dragon has Landed".
    }

    set done to True.
    break.
}