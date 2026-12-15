import http from 'k6/http';
import { sleep, check } from 'k6';

export const options = {
  stages: [{ duration: '30s', target: 5 }, { duration: '60s', target: 10 }, { duration: '30s', target: 0 }],
  thresholds: { http_req_failed: ['rate<0.01'], http_req_duration: ['p(95)<500'] }
};

const baseUrl = __ENV.ROUTERIDE_URL || 'http://127.0.0.1:4173';

export default function () {
  const page = http.get(baseUrl + '/');
  check(page, { 'home HTTP 200': r => r.status === 200, 'RouteRide title': r => r.body.includes('RouteRide') });
  const data = http.get(baseUrl + '/data/buses.json');
  check(data, { 'bus JSON HTTP 200': r => r.status === 200 });
  sleep(1);
}
