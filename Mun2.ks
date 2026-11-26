Wait 1.
print "3".
Wait 1.
print "2".
Wait 1.
print "1".
Wait 1.
print ">>>START<<<".


STAGE.
LOCK Throttle to 1.
LOCK Steering to Heading(90, 90).
WAIT UNTIL Ship:Altitude>7000.
SET MaxFuel to STAGE:OXIDIZER.
LOCK Steering to Heading(90,90-70*(1-STAGE:OXIDIZER/MaxFuel)).
WAIT UNTIL STAGE:OXIDIZER<1.
LOCK Steering to PROGRADE.
LOCK Throttle to 0.
WAIT 1.
STAGE.


LOCK Steering to PROGRADE.
LOCK Throttle to 0.
WAIT 1.
STAGE.

//Ждем апоапсиса
UNTIL ETA:Apoapsis<1
{
clearscreen.
print "ETA:Apo: " + ETA:Apoapsis.
If ETA:Apoapsis<15 set kuniverse:timewarp:warp to 0.
}

//Начинаем циркуляризацию
STAGE.
LOCK Throttle to 1.

set StopBurn to false.
until StopBurn
{
	Set CirkData to ApoBurn. //Достаем данные по тангажу и прочее из функции ApoBurn

	if CirkData[4]<0
		set StopBurn to true.	//Если достигли 1й космической, то стоп.
	else if CirkData[4]<100		//Если дельта до 1й космической менее 100м/с, то начинаем плавно снижать тягу.
		LOCK Throttle to Max(CirkData[4]/100, 0.01).

	LOCK Steering to Heading(90, CirkData[0]). //Угол тагажа выставляем по данным, возвращенным функцией.

// Чего возвращает ApoBurn
//				0	1	2   3     4    5 			
//	RETURN LIST(Fi, Vh, Vz, Vorb, dVh, DeltaA).	
	
	clearscreen.
	print "Fi: "+CirkData[0].	
	print "Vh: "+CirkData[1].
	print "Vz: "+CirkData[2].	
	print "Vorb: "+CirkData[3].	
	print "dVh: "+CirkData[4].		
	print "DeltaA: "+CirkData[5].	
}

//Мы на орбите, выключаем тягу.
LOCK Throttle to 0.
Set SHIP:CONTROL:PILOTMAINTHROTTLE to 0.
unlock steering.

WAIT 1.

clearscreen.
print "WE'RE ON ORBIT!".
WAIT 5.
print "Apoapsis: " + Ship:Orbit:Apoapsis.
WAIT 1.
print "Periapsis: " + Ship:Orbit:Periapsis.
WAIT 1.
print "Eccentricity: " + Ship:Orbit:Eccentricity.
WAIT 5.

LOCK Steering TO PROGRADE.

print "Calculating munar angle...".
WAIT 10.

UNTIL CheckMunAngle
{
	WAIT 1.
	clearscreen.
}

print "Transfer start!".

SET Man_point TO PROGRADE.
LOCK Steering TO Man_point.
WAIT 5.
UNTIL ORBIT:Apoapsis>body("Mun"):ALTITUDE-body("Mun"):SOIRADIUS+100000
{
	if (orbit:Apoapsis/(body("Mun"):ALTITUDE-body("Mun"):SOIRADIUS+100000)<0.9)
	{
		Lock Throttle to 1.
	}
	else{
		Lock Throttle to 0.1.
	}	
}

set SHIP:CONTROL:PILOTMAINTHROTTLE to 0.
set Throttle to 0. WAIT 1.


UNTIL (Ship:Body=Body("Mun"))
{
	WAIT 60.
}
set kuniverse:timewarp:warp to 0.
print "Lets farm science from Mun high orbit".
ScienceExp("Goo1", FALSE).
ScienceExp("Therm1", FALSE).
ScienceExp("Bar1", FALSE).
ScienceExp("SC1", FALSE).

UNTIL (Ship:Body = Body("Kerbin"))
{
	WAIT 60.
}
set kuniverse:timewarp:warp to 0.
print "Lets farm science from Kerbin high orbit".
ScienceExp("Goo2", FALSE).
ScienceExp("Therm2", FALSE).
ScienceExp("Bar2", FALSE).
TOGGLE LIGHTS.

SetPeriapsis(40000).

LOCK Throttle to 0.
Set SHIP:CONTROL:PILOTMAINTHROTTLE to 0.
Unlock Steering.

WAIT UNTIL Ship:ALTITUDE<250000.
set kuniverse:timewarp:warp to 0.
LOCK Steering to -SHIP:VELOCITY:SURFACE. //Ориентация хитшилда против скорости
WAIT UNTIL Ship:ALTITUDE<70000.

LOCK Throttle to 1.
WAIT UNTIL STAGE:OXIDIZER<1.

WAIT UNTIL ALT:RADAR<3000.
STAGE.
TOGGLE GEAR.
Unlock Steering.

WAIT UNTIL (STATUS = "LANDED") OR (STATUS = "SPLASHED").
print "WELLCOME BACK TO KERBIN!".

function CalculateMunAngle
{
	SET A1 to (2*Body("Kerbin"):radius + Body("Mun"):altitude + ship:altitude - Body("Mun"):SOIRADIUS+100000)/2.
	SET A2 to Body("Kerbin"):radius+Body("Mun"):altitude.
	return 180*(1 - (A1/A2)^1.5).
}

FUNCTION CheckMunAngle
{
	set VecS to Ship:position-Body("Kerbin"):position.
	set VecM to Body("Mun"):position-Body("Kerbin"):position.
	set VecHV to VXCL(ship:up:vector, ship:velocity:orbit).
	set VecSM to Body("Mun"):position-Ship:position.
	set m_angle to CalculateMunAngle.
	set cur_angle to VANG(VecM,VecS).
	if VANG(VecHV,VecSM)>90
		set cur_angle to -cur_angle.
	print "Munar angle: " + m_angle.
	print "Current angle: " + cur_angle.
	if ABS(cur_angle - m_angle) < 6
		set kuniverse:timewarp:warp to 0.
	return ABS(cur_angle - m_angle) < 3.
}

//Считает угол к горизонту в апоцентре при циркуляризации.
FUNCTION ApoBurn
{
	set Vh to VXCL(Ship:UP:vector, ship:velocity:orbit):mag.	//Считаем горизонтальную скорость
	set Vz to ship:verticalspeed. // это вертикальная скорость
	set Rad to ship:Body:radius+ship:altitude. // Радиус орбиты.
	set Vorb to sqrt(ship:Body:Mu/Rad). //Это 1я косм. на данной высоте.
	set g_orb to ship:Body:Mu/Rad^2. //Ускорение своб. падения на этой высоте.
	set ThrIsp to EngThrustIsp. //EngThrustIsp возвращает суммарную тягу и средний Isp по всем активным двигателям.
	set AThr to ThrIsp[0]*Throttle/(ship:mass). //Ускорение, которое сообщают ракете активные двигатели при тек. массе. 
	set ACentr to Vh^2/Rad. //Центростремительное ускорение.
	set DeltaA to g_orb-ACentr-Max(Min(Vz,2),-2). //Уск своб падения минус центр. ускорение с поправкой на гашение вертикальной скорости.
	set Fi to arcsin(DeltaA/AThr). // Считаем угол к горизонту так, чтобы держать вертикальную скорость = 0.
	set dVh to Vorb-Vh. //Дельта до первой косм.
	RETURN LIST(Fi, Vh, Vz, Vorb, dVh, DeltaA).	//Возвращаем лист с данными.
}

//EngThrustIsp возвращает суммарную тягу и средний Isp по всем активным двигателям.
FUNCTION EngThrustIsp
{
	//создаем пустой лист ens
  set ens to list().
  ens:clear.
  set ens_thrust to 0.
  set ens_isp to 0.
  set ens_fuelflow to 0.
  //запихиваем все движки в лист myengines
  list engines in myengines.
	
	//забираем все активные движки из myengines в ens.
  for en in myengines {
    if en:ignition = true and en:flameout = false {
      ens:add(en).
    }
  }
	//собираем суммарную тягу и Isp по всем активным движкам
  for en in ens {
    set ens_thrust to ens_thrust + en:availablethrust.
    set ens_isp to ens_isp + en:isp.
    set ens_fuelflow to ens_fuelflow + en:fuelflow.
	}
  //Тягу возвращаем суммарную, а Isp средний.
  RETURN LIST(ens_thrust, ens_isp/ens:length, ens_fuelflow).
}


// Эта функция активирует науч модуль с указанным именем
FUNCTION ScienceExp 
{
PARAMETER SciBlockName. // Принимаем имя термометра
PARAMETER Transmit. //Транслировать или сохранить данные эксперимента.
set SciBlock to ship:partsTagged(SciBlockName)[0]. // Находим соотв. деталь корабля и помещаем в переменную gradusnik
set ScienceModule to SciBlock:GetModule("ModuleScienceExperiment"). // Находим внутри этой части модуль, отвечающий за "науку".
ScienceModule:DEPLOY. // Активируем его.
IF Transmit {
WAIT UNTIL ScienceModule:HASDATA.
if ADDONS:RT:HASCONNECTION(SHIP){
	ScienceModule:TRANSMIT.
	PRINT "Science data from " + SciBlockName + " transmitted to KSC".}
else {
	PRINT "!!! NO CONNECTION !!!".
}
	
}
ELSE PRINT "Science data stored in " + SciBlockName.
}

FUNCTION SetPeriapsis
{
DECLARE PARAMETER PH.
set StopBurn to false.
	UNTIL StopBurn
	{
		clearscreen.	
		set ThrIsp to EngThrustIsp. //EngThrustIsp возвращает суммарную тягу и средний Isp по всем активным двигателям.
		set AThr to ThrIsp[0]/(ship:mass). //Ускорение, которое сообщают ракете активные двигатели при тек. массе. 
		if SAS TOGGLE SAS. //Выключаем SAS

		//Если перицентр выше желаемого значения, то работаем против горизонтальной скорости и опускаем его. Иначе - поднимаем перицентр, работая по вектору горизонтальной скорости.	
		if Ship:ORBIT:Periapsis>PH 
			set Vh to -VXCL(Ship:UP:vector, ship:velocity:orbit).
		else
			set Vh to VXCL(Ship:UP:vector, ship:velocity:orbit).		

		SET CV TO VECDRAWARGS(V(0,0,0), Vh:NORMALIZED*10, RGB(1,0,0), "Horizontal Velocity: "+Vh:MAG + " m/s" , 1.0, TRUE, 0.2).			
		LOCK Steering to Vh.

		if VANG(Vh, ship:facing:forevector)<1
			LOCK Throttle to 0.1.
		else
			LOCK Throttle to 0.
			
		print "Set Periapsis to " + PH.
		print "Current Periapsis: " + Ship:Orbit:Periapsis.

		if ABS(Ship:ORBIT:Periapsis-PH)<1000
			{
				set StopBurn to true.
				print "Periapsis correction complete.".				
			}
	}
	LOCK Throttle to 0.
	Set SHIP:CONTROL:PILOTMAINTHROTTLE to 0.
	clearvecdraws().
	UNLOCK Steering.
}
