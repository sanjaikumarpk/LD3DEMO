(function(){
  'use strict';
  const STORAGE_BOOKINGS='routeride_bookings_v1';
  const STORAGE_SEATS='routeride_seat_state_v1';
  const STORAGE_RELEASE='routeride_release_version';

  function safeParse(key,fallback){
    try{const raw=localStorage.getItem(key);if(!raw)return fallback;const value=JSON.parse(raw);return value;
    }catch(error){if(window.RouteRideTelemetry)window.RouteRideTelemetry.send('storage_error',{key});return fallback;}
  }

  function readBookings(){
    const data=safeParse(STORAGE_BOOKINGS,[]);
    if(!Array.isArray(data))return [];
    return data.filter(b=>b&&typeof b.reference==='string'&&typeof b.busId==='string'&&typeof b.status==='string'&&Array.isArray(b.seats));
  }
  function writeBookings(bookings){localStorage.setItem(STORAGE_BOOKINGS,JSON.stringify(bookings));}
  function readSeatState(){const data=safeParse(STORAGE_SEATS,{});return data&&typeof data==='object'&&!Array.isArray(data)?data:{};}
  function writeSeatState(state){localStorage.setItem(STORAGE_SEATS,JSON.stringify(state));}
  function releaseSeatKey(busId,date){return busId+'|'+date;}

  function setRecoveryMessage(){
    const status=document.getElementById('app-status');
    if(status){status.textContent='Some saved browser data was invalid and was safely ignored.';status.classList.add('visible');setTimeout(()=>status.classList.remove('visible'),5000);}
  }

  function detectInvalidStorage(){
    const rawBookings=localStorage.getItem(STORAGE_BOOKINGS);
    if(rawBookings){try{const data=JSON.parse(rawBookings);if(!Array.isArray(data)||data.some(b=>!b||typeof b.reference!=='string'||!Array.isArray(b.seats)))setRecoveryMessage();}catch(_){setRecoveryMessage();}}
    const rawSeats=localStorage.getItem(STORAGE_SEATS);
    if(rawSeats){try{const data=JSON.parse(rawSeats);if(!data||typeof data!=='object'||Array.isArray(data))setRecoveryMessage();}catch(_){setRecoveryMessage();}}
  }

  function generateReference(){
    const existing=new Set(readBookings().map(b=>b.reference));
    let reference;
    do{const random=crypto&&crypto.randomUUID?crypto.randomUUID().replace(/-/g,'').slice(0,8).toUpperCase():Math.random().toString(36).slice(2,10).toUpperCase();reference='RR-'+random;}while(existing.has(reference));
    return reference;
  }

  function getActiveBookedSeats(busId,date){
    const bookings=readBookings();
    const seats=new Set();
    bookings.forEach(booking=>{if(booking.status==='Confirmed'&&booking.busId===busId&&booking.journeyDate===date)booking.seats.forEach(seat=>seats.add(seat));});
    const seatState=readSeatState();
    (seatState[releaseSeatKey(busId,date)]||[]).forEach(seat=>seats.add(seat));
    return seats;
  }

  function createBooking(booking){
    const bookings=readBookings();
    bookings.push(booking);writeBookings(bookings);
    const seatState=readSeatState();const key=releaseSeatKey(booking.busId,booking.journeyDate);const current=new Set(seatState[key]||[]);booking.seats.forEach(seat=>current.add(seat));seatState[key]=Array.from(current);writeSeatState(seatState);try{localStorage.setItem(STORAGE_RELEASE,'1.0.0');}catch(_){}}

  function cancelBooking(reference){
    const bookings=readBookings();const index=bookings.findIndex(b=>b.reference===reference&&b.status==='Confirmed');if(index<0)return false;
    const booking=bookings[index];booking.status='Cancelled';writeBookings(bookings);
    const seatState=readSeatState();const key=releaseSeatKey(booking.busId,booking.journeyDate);const remaining=(seatState[key]||[]).filter(seat=>!booking.seats.includes(seat));
    const otherActiveBookings=readBookings().filter(b=>b.status==='Confirmed'&&b.busId===booking.busId&&b.journeyDate===booking.journeyDate);
    const protectedSeats=new Set();otherActiveBookings.forEach(b=>b.seats.forEach(seat=>protectedSeats.add(seat)));seatState[key]=remaining.filter(seat=>protectedSeats.has(seat));writeSeatState(seatState);return true;
  }

  window.RouteRideBooking={STORAGE_BOOKINGS,STORAGE_SEATS,STORAGE_RELEASE,safeParse,readBookings,writeBookings,readSeatState,writeSeatState,detectInvalidStorage,generateReference,getActiveBookedSeats,createBooking,cancelBooking,setRecoveryMessage};
})();
