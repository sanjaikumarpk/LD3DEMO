(function(){
  'use strict';
  const endpoint = window.ROUTERIDE_TELEMETRY_ENDPOINT || '';
  const send = (eventName, details) => {
    if (!endpoint) return;
    try {
      const payload = JSON.stringify({event:eventName,details:details||{},timestamp:new Date().toISOString()});
      if (navigator.sendBeacon) navigator.sendBeacon(endpoint,payload);
      else fetch(endpoint,{method:'POST',headers:{'Content-Type':'application/json'},body:payload,keepalive:true}).catch(()=>{});
    } catch (_) {}
  };
  window.RouteRideTelemetry={send};
  window.addEventListener('load',()=>{try{const timing=performance.getEntriesByType('navigation')[0];send('page_load',{durationMs:timing?Math.round(timing.duration):null});}catch(_){}});
  window.addEventListener('error',(event)=>{send('javascript_error',{message:String(event.message||'Unknown error')});});
})();
