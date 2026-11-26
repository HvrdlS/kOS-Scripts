clearscreen.
settings().
boostback().
coast().
entry().
landing().


function settings {
  unlock all.
  set ship:control:pilotmainthrottle to 0.
  set errorScalling to 1.
  set preset to "LZ-2". // Your preset where to land
  set entryburnmode to 3.
  set engnum to 3.
  set oldTime to time:seconds.
  set gm to 1.
  if preset = "LZ-1" {
    set landingZone to latlng(-0.195523668957612,-74.4851660606608).
  } else if preset = "LZ-2" {
    set landingZone to latlng(-0.205430319,-74.47302929).
  } else if preset = "LZ-4" {
    set landingZone to latlng(-0.556128,-88.461235).
  } else if preset = "BFT" {
    set landingZone to vessel("Big Floating Thing"):geoposition.
  } else if preset = "MMWAM" {
    set landingZone to vessel("My Mum Wonders About Me"):geoposition.
  } else if preset = "LIOP" {
    set landingZone to vessel("Land In One Piece"):geoposition.
  }

  if preset = "LZ-1" or preset = "LZ-2" or preset = "LZ-4" {
    lock altit to alt:radar - 21.5.
  } else {
    lock altit to altitude - 22.7.
  }

  LBCalc().
  for eng in engList { set eng:thrustlimit to 100. }
  set entryburnalt to 27000.
  set speedcancelonentry to 150.
  set lngoff to (landingZone:lng - getImpact():lng)*10472.
  set latoff to (landingZone:lat - getImpact():lat)*10472.
  set myvel to ship:velocity:surface.
  set grav to constant:g * body:mass / body:radius^2.
  set maxAccel to (shippossiblethr / ship:mass) - grav.	
  set LBAlt to ship:verticalspeed^2 / (2 * maxAccel).		
  set ImpactTime to altit / abs(ship:verticalspeed).
  set Thr to LBAlt / altit.	
  sas off.
  rcs on.
}

function boostback {
  set n to time:seconds.
  set t to time:seconds - n.
  set sstatus to "Boostback burn starting, T+ " + round(t,1) + " Seconds".
  toggle ag7. //Turn off all engines, but left the center
  toggle ag6. //Turn on two aditional engines
  set steeringManager:maxstoppingtime to 0.25.
  set steeringManager:yawts to 0.5.
  set steeringManager:pitchts to 0.5.
  lock steering to -vxcl(up:vector, errorVector).
  lock throttle to 0.2.
  set ti to time:seconds + 6.
  until time:seconds > ti {
    printing().
  }

  lock throttle to 1.
  set sstatus to "Boostback burn has started, T+ " + round(t,1) + " Seconds".
  until abs(errorVector:mag) < 6000 {
    printing().
  }

  set sstatus to "Boostback burn is ending, two side engines cutoff".
  toggle ag6.
  until abs(errorVector:mag) < 100 {
    printing().
  }

  wait 2.
  set sstatus to "Boostback burn shutdown, T+ " + round(t,1) + " Seconds".
  lock throttle to 0.
  wait 2.
  toggle brakes.
  unlock steering.
  unlock throttle.
  set sstatus to "Coast, grid fins deployed, T+ " + round(t,1) + " Seconds".
}


function coast {
  when ship:verticalspeed <= 0 then {
    set sstatus to "Booster has reached apoapsis, T+ " + round(t,1) + " Seconds".
  }
  
  set steeringManager:maxstoppingtime to 0.025.
  lock steering to heading(270,90).
  until vang(up:vector, ship:facing:vector) < 3 and ship:verticalspeed < -20 {
    printing().
  }

  set sstatus to "Booster has reached apoapsis, orienting retrograde for entry burn, T+ " + round(t,1) + " Seconds".
  lock steering to srfretrograde.
}


function entry {
  until altit < entryburnalt + 7000 {
    printing().
  }

  set sstatus to "Using RCS to push fuel down to the engines, 7km till entry burn, T+ " + round(t,1) + " Seconds".
  set ship:control:fore to 1.
  set ti to time:seconds + 5.
  until time:seconds > ti {
    printing().
  }

  set sstatus to "Awaiting for entry burn, T+ " + round(t,1) + " Seconds".
  set ship:control:fore to 0.
  set steeringManager:maxstoppingtime to 1.
  set steeringManager:yawts to 1.
  set steeringManager:pitchts to 1.
  until altit < entryburnalt {
    printing().
  }

  set sstatus to "Entry burn starting, one engine, T+ " + round(t,1) + " Seconds".
  set targetspeedonentry to myvel:mag - speedcancelonentry.
  lock throttle to 1.
  if entryburnmode = 1 {
    until myvel:mag < targetspeedonentry {
      printing().
    }

  } else {
    wait 2.
    toggle ag6.
    set sstatus to "Entry burn starting, three engines lit, T+ " + round(t,1) + " Seconds".
    until myvel:mag < targetspeedonentry {
      printing().
    }

    toggle ag6.
    set sstatus to "Entry burn shutting, two engines shutdown, T+ " + round(t,1) + " Seconds".
    wait 2.
  }

  set sstatus to "Entry burn shutdown, T+ " + round(t,1) + " Seconds".
  print sstatus.
  lock throttle to 0.
  wait 0.1.
  toggle ag6.
  wait 2.
  set sstatus to "Controlled descent".
  set aoa to 45.
  lock steering to steer.
  set engnum to 3.
  lbcalc().
  until altit < LBAlt and altit < 3000 {
    printing().
    lbcalc().
    if lngoff < 200 and lngoff > -200 and latoff < 200 and latoff > -200 and altit > 3000 {
      set aoa to 15.
    } else {
      set aoa to 45.
    }
  }
}


function landing {
  set sstatus to "Landing burn has started, T+ " + round(t,1) + " Seconds".
  toggle ag6.
  set aoa to -2.
  wait 0.1.
  lock steering to steer.
  lock throttle to Thr.
  wait 1.
  toggle ag6.
  wait 0.01.
  until ship:velocity:surface:mag < 90 {
    Steer().
    printing().
    lbcalc().
  }

  lock aoa to -1 * max(1,(errorVector():mag/2)).
  until altit < 100 {
    Steer().
    printing().
    lbcalc().
  }
      
  toggle gear.
  set sstatus to "Landing burn, landing legs are deploying, T+ " + round(t,1) + " Seconds".
  until altit < 70 {
    printing().
    lbcalc().
  }

  lock steering to lookdirup(-ship:velocity:surface,ship:facing:topvector).
  set sstatus to "Landing burn, orienting retrograde, T+ " + round(t,1) + " Seconds".
  until ship:verticalspeed > -1 and ship:verticalspeed < 1 {
    printing().
    lbcalc().
  }

  set sstatus to "Touchdown, T+ " + round(t,1) + " Seconds".
  set lngoff to (landingZone:lng - geoposition:lng)*10472. 
  set latoff to (landingZone:lat - geoposition:lat)*10472. 
  set now1 to time:seconds.
  lock ti1 to time:seconds-now1.
  set topVec to ship:facing:topvector.
  lock steering to lookDirUp(up:vector, topVec).
  lock throttle to max(0.05, 0.5-ti1).
  until ship:status = "Landed" or ship:status = "Splashed" {
    printing().
    lbcalc().
  }

  set t to t.
  set sstatus to "Landing confirmed, T+ " + round(t,1) + " Seconds".
  lock throttle to 0.05.
  wait 1.
  lock throttle to 0.
  print preset + ", landing confirmed, getting ready for post landing procedures, T+ " + round(t,1) + " Seconds".
  set now1 to time:seconds.
  lock ti to time:seconds - now1.
  wait 1.
  unlock steering.
  until ti > 20 {
    printing().
  }

  set sstatus to "Shutting down all systems, unlocking controls, T+ " + round(t,1) + " Seconds".
  print sstatus.
  unlock steering.
  unlock throttle.
  sas off.
  rcs off.
  toggle brakes.
}


function abortofscript {
  clearscreen.
  print "Program aborted".
  shutdown.
}


function printing {
  clearscreen.
  set t to time:seconds - n.
  set myvel to ship:velocity:surface.
  set lngoff to (landingZone:lng - getImpact:lng)*10472.
  set latoff to (landingZone:lat - getImpact:lat)*10472.	
  print "Welcome to Falcon 9 Landing Software".
  print "Your preset is " +  preset.
  print "Status: " + sstatus.
  print "T+ since start of script to landing: " + round(t,1) + " Seconds".
  print "Entry burn altitude: " + entryburnalt + " Meters".
  print "Error(M): " + errorVector:mag.
  print "Latoff(M): " + latoff.
  print "Lngoff(M): " + lngoff.
  print "Press 10 to abort current program".
}

function LBCalc {
  list engines in engList.
  set engpossibleThrust to engList[0]:possiblethrust.
  for e in engList {
    if e:possiblethrust > engpossibleThrust {
      set engpossibleThrust to e:possiblethrust.
    }
  }

  set myvel to ship:velocity:surface.
  set grav to constant:g * body:mass / body:radius^2.
  set shippossiblethr to engpossibleThrust*engnum.
  set maxAccel to (shippossiblethr / ship:mass) - grav.	
  set LBAlt to ship:verticalspeed^2 / (2 * maxAccel).		
  set ImpactTime to altit / abs(ship:verticalspeed).
  set Thr to LBAlt / altit.
  print "Landing Burn Altitude : " + LBAlt + " Meters".
  print "Ship possible thrust: "  + shippossiblethr + " kN".
}

function getImpact {
  if gm = 1 {
    local localTime is time:seconds.
    local impactData is impact_UTs().
    local impactLatLng is ground_track(POSITIONAT(SHIP,impactData["time"]),impactData["time"]).
    local oldTime is localTime.
    return impactLatLng.
  }

  return impactLatLng.
}

function errorVector {
  return getImpact():position - landingZone:position.
}

function Steer {
  local errorVector is errorVector().
  local velVector is -ship:velocity:surface.
  local result is velVector + errorVector*1.
  if vang(result, velVector) > aoa
  {
    set result to velVector:normalized + tan(aoa)*errorVector:normalized.
  }

  return lookdirup(result, facing:topvector).
}

function impact_UTs {//returns the UTs of the ship's impact, NOTE: only works for non hyperbolic orbits
	parameter minError is 1.
	if not (defined impact_UTs_impactHeight) { global impact_UTs_impactHeight is 0. }
	local startTime is TIME:SECONDS.
	local craftOrbit is SHIP:ORBIT.
	local sma is craftOrbit:SEMIMAJORAXIS.
	local ecc is craftOrbit:ECCENTRICITY.
	local craftTA is craftOrbit:TRUEANOMALY.
	local orbitPeriod is craftOrbit:PERIOD.
	local ap is craftOrbit:APOAPSIS.
	local pe is craftOrbit:PERIAPSIS.
	local impactUTs is time_betwene_two_ta(ecc,orbitPeriod,craftTA,alt_to_ta(sma,ecc,SHIP:BODY,MAX(MIN(impact_UTs_impactHeight,ap - 1),pe + 1))[1]) + startTime.
	local newImpactHeight is ground_track(POSITIONAT(SHIP,impactUTs),impactUTs):TERRAINHEIGHT.
	set impact_UTs_impactHeight to (impact_UTs_impactHeight + newImpactHeight) / 2.
	return lex("time",impactUTs,//the UTs of the ship's impact
	"impactHeight",impact_UTs_impactHeight,//the aprox altitude of the ship's impact
	"converged",((abs(impact_UTs_impactHeight - newImpactHeight) * 2) < minError)).//will be true when the change in impactHeight between runs is less than the minError
}

function alt_to_ta {//returns a list of the true anomalies of the 2 points where the craft's orbit passes the given altitude
	parameter sma,ecc,bodyIn,altIn.
	local rad is altIn + bodyIn:RADIUS.
	local taOfAlt is arccos((-sma * ecc^2 + sma - rad) / (ecc * rad)).
	return list(taOfAlt,360-taOfAlt).//first true anomaly will be as orbit goes from PE to AP
}

function time_betwene_two_ta {//returns the difference in time between 2 true anomalies, traveling from taDeg1 to taDeg2
	parameter ecc,periodIn,taDeg1,taDeg2.
	
	local maDeg1 is ta_to_ma(ecc,taDeg1).
	LOCAL maDeg2 is ta_to_ma(ecc,taDeg2).
	
	local timeDiff is periodIn * ((maDeg2 - maDeg1) / 360).
	
	return mod(timeDiff + periodIn, periodIn).
}

function ta_to_ma {//converts a true anomaly(degrees) to the mean anomaly (degrees) NOTE: only works for non hyperbolic orbits
	parameter ecc,taDeg.
	local eaDeg is arctan2(sqrt(1-ecc^2) * sin(taDeg), ecc + cos(taDeg)).
	local maDeg is eaDeg - (ecc * sin(eaDeg) * constant:RADtoDEG).
	return mod(maDeg + 360,360).
}

function ground_track {	//returns the geocoordinates of the ship at a given time(UTs) adjusting for planetary rotation over time, only works for non tilted spin on bodies 
	PARAMETER pos,posTime,localBody IS SHIP:BODY.
	LOCAL bodyNorth IS v(0,1,0).//using this instead of localBody:NORTH:VECTOR because in many cases the non hard coded value is incorrect
	LOCAL rotationalDir IS VDOT(bodyNorth,localBody:ANGULARVEL) * CONSTANT:RADTODEG. //the number of degrees the body will rotate in one second
	LOCAL posLATLNG IS localBody:GEOPOSITIONOF(pos).
	LOCAL timeDif IS posTime - TIME:SECONDS.
	LOCAL longitudeShift IS rotationalDir * timeDif.
	LOCAL newLNG IS MOD(posLATLNG:LNG + longitudeShift,360).
	IF newLNG < - 180 { SET newLNG TO newLNG + 360. }
	IF newLNG > 180 { SET newLNG TO newLNG - 360. }
	RETURN LATLNG(posLATLNG:LAT,newLNG).
}