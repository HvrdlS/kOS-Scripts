//Settings
clearscreen.
set TargetAp to 430000+body:radius.
set TargetPe to 150000+body:radius.
lock myvel to ship:velocity:surface.
set Azimuth to 90.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set AfterStageSteer to heading(Azimuth,20).
set startsteer to lookDirUp(up:forevector, ship:facing:topvector).
set PitchKickAngle to heading(Azimuth,85).
set PitchKickAlt to 210.
set GravityTurnAlt to 2060.
lock gravityturn to max(45, 90 * (1 - ship:altitude / 60000)).
set smja to (TargetPe+TargetAp)/2.
lock altdif to TargetPe-ship:altitude.
set targetspeed to sqrt(body:mu*((2/TargetPe)-(1/smja))).
lock speeddif to targetspeed-ship:velocity:orbit:mag.
set n to 60.
set ne to time:seconds+n.
lock t to ne-time:seconds.
until t < 10.000001 {
  wait 0.
  clearscreen.
  print "Left for liftoff: " + t + " Seconds".
  wait 1.
}

set done to False.
until false {
  wait 0.
  //Liftoff
  set rm to 1.
  if rm = 1 {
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
        wait 2.
        set now to time:seconds.
        lock t to time:seconds - now.
        lock throttle to min(1, t/3).
        print "Ignition!".
        wait 2.
        stage.
        print "Liftoff!".
        set engList to ship:partstagged("CE").
        set rm to 2.
        wait 0.
    }

  //Ascent
  wait 0.
  if rm = 2 {
        wait 2.
        lock throttle to 0.95.
        wait until ship:altitude > PitchKickAlt - 50.
        lock steering to heading(Azimuth, 90).
        
        wait until ship:altitude > PitchKickAlt.
        lock steering to PitchKickAngle.
        for eng in engList { set eng:thrustlimit to 60. }
        print "PitchKick!".
        print "Throttle down center core".

        wait until ship:altitude > GravityTurnAlt.
        lock steering to heading(Azimuth, gravityturn).
        print "Gravity Turn".

        wait until ship:altitude > 2160.
        lock throttle to 1.35 * twr.
        print "Throttle Down all engines".

        wait until ship:altitude > 4560.
        lock throttle to 0.55.
        print "Throttle up all engines".
    
        wait until ship:altitude > 6260.
        print "Max-Q".
        
        //Booster Separation
        wait until ship:altitude > 31500.
        set now to time:seconds.
        lock t to time:seconds - now.
        lock throttle to max(0, 0.55-t/4).
        wait 3.
        print "BECO".
        stage.
        wait 0.5.
        for eng in engList { set eng:thrustlimit to 100. }
        set now to time:seconds.
        lock t to time:seconds - now.
        lock throttle to min(0.55, t/3).
        print "Throttle up center core".

        //Center Core Separation   
        wait until ship:altitude > 60000.
        set now to time:seconds.
        lock t to time:seconds - now.
        lock throttle to max(0, 0.55-t/3).
        print "MECO".
        rcs on.
        wait 3.5.
        toggle ag2.
        set ship:control:fore to 1.
        wait 1.5.
        stage.
        wait 3.
        lock throttle to 0.01.
        lock steering to AfterStageSteer.
        stage.
        wait 1.
        set now to time:seconds.
        lock t to time:seconds - now.
        lock throttle to min(0.7, t/2).
        set ship:control:fore to 0.
        print "SES-1".
        wait 5.
        stage.

        //Continuing ascent
        wait until ship:apoapsis > 100000.
        lock steering to heading(Azimuth,15).

        //Fairing separation
        wait until ship:altitude > 80050.
        stage.
        print "Fairing Separation Confirmed!".
        lock throttle to 0.4.
        wait 2.
        set p to 25.
        lock steering to heading(Azimuth,p).
        set max_acc to ship:maxthrust/ship:mass.
        set burnlenght to speeddif/max_acc.
        set gr to body:mu/(body:radius+ship:altitude)^2.
        until eta:apoapsis < burnlenght/2 and ship:velocity:orbit:mag > 1800  or ship:apoapsis>(TargetAp-body:radius) {
          clearscreen.
          set max_acc to ship:maxthrust/ship:mass.
          set burnlenght to speeddif/max_acc.
          set gr to body:mu/(body:radius+ship:altitude)^2.
          set p to (sin(((2*altdif)*gr)/(ship:verticalspeed^2)))^(-1).
          print p.
          wait 0.01.
        }

        if ship:apoapsis > TargetAp {
          lock throttle to 0.
          set ship:control:fore to 1.
          wait 1.
          set ship:control:fore to 0.
          set rm to 3.
        } else {
          lock throttle to 1.
          lock steering to heading(Azimuth,-10).
          wait until ship:apoapsis+body:radius>TargetAp-1000.
          lock throttle to 0.
          set ship:control:fore to 1.
          wait 1.
          set ship:control:fore to 0.
          set rm to 3.
        }
    }

  //Making Periapsis and then first orbit
  wait 0.
  if rm = 3 {
        switch to 0.
        unlock steering.
        set ship:control:starboard to 0.1.
        set ship:control:top to 0.1.
        wait 1.
        set ship:control:starboard to 0.
        set ship:control:top to 0.
        run payloaddeploystp1.
        set rm to 4.
    }
  
  //Payload deploying
  if rm = 4 {
        switch to 0.
        run maneuvernodestp1.ks.
        set rm to 5.
    }

  if rm = 5 {
      switch to 0.
      unlock steering.
      set ship:control:starboard to 0.1.
      set ship:control:top to 0.1.
      wait 1.
      set ship:control:starboard to 0.
      set ship:control:top to 0.
      run payloaddeploystp2.
      set rm to 6.
    }

  if rm = 6 {
      switch to 0.
      run maneuvernodestp2.
      set rm to 7.
    }

  if rm = 7 {
      switch to 0.
      run maneuvernodestp3.
      set rm to 8.
    }

  if rm = 8 {
      switch to 0.
      unlock steering.
      set ship:control:starboard to 0.1.
      set ship:control:top to 0.1.
      wait 1.
      set ship:control:starboard to 0.
      set ship:control:top to 0.
      run payloaddeploystp3.
      set rm to 9.
    }

  if rm = 9 {
      switch to 0.
      run deorbitsgeo.
    }

  set done to True.
  break.
}