clearscreen.
preflight().
countdown().
flight().


function abortofscript {
  clearscreen.
  print "Program aborted".
  shutdown.
}


function printing {
  clearscreen.
  if ship:status = "Flying" or ship:verticalspeed > 0 or ship:verticalspeed < 0 or alt:radar > 40 {
    set tpl to time:seconds - n.
  } else {
    set tpl to (n - time:seconds).
  }
  print "Mission status: " + missionstatus.
  print "T: " + round(abs(tpl),1) + " Seconds".
  print "Target apoapsis: " + TargetAp + " Meters".
  print "Target periapsis: " + TargetPe + " Meters".
  print "Target velocity: " + round(TargetVel,2) + " M/S".
  print "Target inclination: " + round(TargetInc,3) + " Degrees".
  print "Azimuth: " + Azimuth.
  print "Press 10 to abort current program".
  wait 0.05.
}


function AzimuthCalc {
  parameter TargetInc.
  local IncInert is arccos(cos(TargetInc)/cos(ship:geoposition:lat)).
  local VelSite is (2*constant:pi*body:radius*cos(ship:geoposition:lat))/body:rotationperiod.
  local VelX is TargetVel*cos(IncInert)-VelSite.
  local VelY is TargetVel*sin(IncInert).
  local AzimuthMath is mod(arctan2(VelX, VelY)+360, 360).
  return mod(AzimuthMath+360,360).
}


function preflight {
  set doLandboosters to "False". /// True/False
  set boosterCPU1 to processor("Booster1MainPC").
  set boosterCPU2 to processor("Booster2MainPC").
  boosterCPU1:connection:sendmessage(doLandboosters).
  boosterCPU2:connection:sendmessage(doLandboosters).


  set missionstatus to "Awaiting for launch window".
  set TargetPe to 120000.
  set TargetAp to 160000.
  set TargetInc to 0.
  if TargetInc <= abs(ship:geoposition:lat) {
    if abs(ship:geoposition:lat) < 0.01 {
      set TargetInc to 0.01.
    } else {
      set TargetInc to abs(ship:geoposition:lat).
    }
  }

  set smja to (TargetPe+body:radius + TargetAp+body:radius) / 2.
  set TargetVel to sqrt(body:mu*((2/(TargetPe+body:radius))-(1/smja))).
  set Azimuth to AzimuthCalc(TargetInc).

  set startsteer to lookDirUp(up:vector, ship:facing:topvector).
  set PitchKickAlt to 130.
  set ThrDownAlt to 2050.
  set MECOAlt to 68000.
  set BECOAlt to 39000.
  set ThrDown2Alt to 60000.
  set FairingAlt to 86000.
  set g to body:mu / body:radius^2.
  set steeringManager:maxstoppingtime to 0.06.
  set engList to ship:partstagged("BE").
  set engList1 to ship:partstagged("CE").
  set sec to 30.
  set minut to 31.
  set hour to 5.
  set clock to "05:31:20".
  lights off.
  sas off.
  set n to time:seconds + ((hour-time:hour)*60+minut-time:minute)*60+(sec-time:second).
  set t to (n - time:seconds).
  set rclock to time:clock.
  until t < 30 {
    set t to (n - time:seconds).
    set rclock to time:clock.
    printing().
  }

  ag5 on.
  until rclock >= clock and rclock <= clock {
    set t to (n - time:seconds).
    set rclock to time:clock.
    printing().
  }

  set n to time:seconds+10.
  lock t to n-time:seconds.
  set missionstatus to "Ready for launch, T- " + round(t,1) + " Seconds".
}


function countdown {
  until t <= 6 {
    printing().
  }

  stage.
  set missionstatus to "Water deluge activation, T- " + round(t,1) + " Seconds".
  until t <= 3 {
    printing().
  }

  stage.
  lock throttle to 0.01.
  set missionstatus to "Ignition, T- " + round(t,1) + " Seconds".
  until t <= 2 {
    printing().
  }

  set missionstatus to "Full thrust, T- " + round(t,1) + " Seconds".
  set now to time:seconds.
  lock ti to time:seconds - now.
  lock throttle to min(1, ti/1).
  until t <= 0 {
    printing().
  }
   
  stage.
  lock steering to startsteer.
  set n to time:seconds.
  set tpl to time:seconds - n.
  set missionstatus to "Liftoff!, T+ " + round(tpl,1) + " Seconds".
}


function inflightvars {
  if ship:availablethrust > 0 {
    set twr to ship:mass * g / ship:availablethrust.
  } else if ship:availablethrust = 0 {
    set twr to 0.
  }
  set pitchcalc to 90-((((ship:apoapsis/TargetPe)^0.7))*90).
}


function flight {
  until altitude > 140 {
    printing().
    inflightvars().
  }

  set missionstatus to "Falcon has cleared the towers, T+ " + round(tpl,1) + " Seconds".
  until altitude > PitchKickAlt - 50 {
    printing().
    inflightvars().
  }

  set missionstatus to "Pitch, roll program, T+ " + round(tpl,1) + " Seconds".
  lock steering to heading(Azimuth, pitchcalc).
  until altitude > ThrDownAlt {
    printing().
    inflightvars().
  }

  set missionstatus to "Throttle down, T+ " + round(tpl,1) + " Seconds".
  for eng in engList1 { set eng:thrustlimit to 70. }
  lock throttle to 1.48 * twr.
  set oldq to ship:q.
  wait 0.01.
  set newq to ship:q.
  until newq < oldq {
    printing().
    inflightvars().
    set oldq to ship:q.
    wait 0.01.
    set newq to ship:q.
  }

  set missionstatus to "Max-Q is reached, " + round(newq*constant:atmtokpa,3) + "kP, " +  "T+ " + round(tpl,1) + " Seconds".
  set ti to time:seconds+15.
  until time:seconds > ti {
    printing().
    inflightvars().
  }

  set missionstatus to "Throttle up, T+ " + round(tpl,1) + " Seconds".
  for eng in engList { set eng:thrustlimit to 100. }
  for eng in engList1 { set eng:thrustlimit to 90. }
  lock throttle to 2.5*twr.
  until altitude > BECOAlt {
    printing().
    inflightvars().
  }

  set missionstatus to "BECO, T+ " + round(tpl,1) + " Seconds".
  set now to time:seconds.
  lock ti to time:seconds - now.
  set thr to throttle.
  lock throttle to thr.
  until ti > 2 {
    set throttle1 to max(0.05, thr-ti/1.5).
    for eng in engList { set eng:thrustlimit to throttle1*100. }
    printing().
    inflightvars().
  }

  set missionstatus to "Booster separation, T+ " + round(tpl,1) + " Seconds".
  stage.
  until ti > 3 {
    printing().
    inflightvars().
  }

  set missionstatus to "Center core throttle up, T+ " + round(tpl,1) + " Seconds".
  for eng in engList1 { set eng:thrustlimit to 100. }
  lock throttle to 2.2*twr.
  until altitude > ThrDown2Alt {
    printing().
    inflightvars().
  }

  set missionstatus to "Throttle down before MECO, T+ " + round(tpl,1) + " Seconds".
  lock throttle to 2*twr.
  until altitude > MECOAlt {
    printing().
    inflightvars().
  }

  set missionstatus to "MECO, T+ " + round(tpl,1) + " Seconds".
  set now to time:seconds.
  lock ti to time:seconds - now.
  set thr to throttle.
  lock throttle to max(0, thr-ti/1).
  rcs on.
  set ti1 to time:seconds+4.
  until time:seconds > ti1 {
    printing().
    inflightvars().
  }

  set missionstatus to "Stage separation, T+ " + round(tpl,1) + " Seconds".
  lights on.
  toggle ag2.
  stage.
  set ship:control:fore to 1.
  set ti1 to time:seconds+5.
  until time:seconds > ti1 {
    printing().
    inflightvars().
  }

  set missionstatus to "SES-1, T+ " + round(tpl,1) + " Seconds".
  lock throttle to 0.01.
  stage.
  wait 1.
  set now to time:seconds.
  lock ti to time:seconds - now.
  lock throttle to min(0.5, ti/1).
  set ship:control:fore to 0.
  set steeringManager:maxstoppingtime to 0.6.
  set ti1 to time:seconds+3.
  until time:seconds > ti1 {
    printing().
    inflightvars().
  }

  set missionstatus to "SES-1, protection ring separation, T+ " + round(tpl,1) + " Seconds".
  stage.
  until altitude > FairingAlt {
    printing().
    inflightvars().
  }

  set missionstatus to "Fairing separation, T+ " + round(tpl,1) + " Seconds".
  stage.
  set ti1 to time:seconds+3.
  until time:seconds > ti1 {
    printing().
    inflightvars().
  }

  set missionstatus to "Guidance program is initiating till targeted parking orbit is reached, T+ " + round(tpl,1) + " Seconds".
  set pi1 to pidloop(0.05,0,0.001, 0.25,1).
  set pi2 to pidloop(0.005,0,0.001, -40,65).
  set thr to 0.5.
  lock throttle to thr.
  set pitch to 35.
  lock steering to heading(Azimuth, pitch).
  pid1().
  pid2().
  lock throttle to 0.5.
  lock steering to heading(Azimuth, 2).
  until ship:apoapsis >= TargetAp-500 {
    printing().
  }

  set missionstatus to "SECO-1, T+ " + round(tpl,1) + " Seconds".
  lock throttle to 0.
  wait 0.1.
  set ship:control:fore to -1.
  set now1 to time:seconds.
  lock ti1 to time:seconds-now1.
  until ti1 > 1 {
    printing().
    inflightvars().
  }

  set ship:control:fore to 0.
  run maneuvernodeinter.
  run payloaddeploy.
}


function pid1 {
  set targeteta1 to 120.
  set pi1:setpoint to targeteta1.
  set pi2:setpoint to TargetPe*1.01.
  until ship:apoapsis > TargetPe*1.01 {    
    printing().
    set thr to pi1:update(time:seconds,eta:apoapsis).  
    set pitch to pi2:update(time:seconds,ship:apoapsis).  
  }  
}


function pid2 {
  set targeteta2 to 15.
  set pi1:setpoint to targeteta2.
  set pi3 to pidloop(0.06,0,0.001, 0.25,1).
  set pi4 to pidloop(0.5,0,0.05, -10,30).
  set pi3:setpoint to 5.
  set pi4:setpoint to 5.
  until ship:periapsis >= TargetPe-10000 {
    printing().
    set thr to pi1:update(time:seconds,eta:apoapsis).  
    set pitch to pi2:update(time:seconds,ship:apoapsis).
    set targeteta2 to (((TargetPe-ship:periapsis)/targeteta1)/targeteta1)+10.
    set pi1:setpoint to targeteta2.
    set pi2:setpoint to TargetPe*1.01.
    if ship:verticalspeed < 5 {
      set thr to pi3:update(time:seconds,ship:verticalspeed).
      set pitch to pi4:update(time:seconds, ship:verticalspeed).
    }   
  }
}