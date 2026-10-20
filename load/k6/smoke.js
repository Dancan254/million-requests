// Phase 0 harness check: proves k6 -> app -> Grafana is wired. Not a benchmark.
import http from 'k6/http';
import { check } from 'k6';

const BASE_URL = __ENV.BASE_URL || 'http://localhost:8080';

export const options = {
  summaryTrendStats: ['med', 'p(99)', 'p(99.9)', 'max'],
  scenarios: {
    smoke: {
      executor: 'constant-arrival-rate',
      rate: Number(__ENV.RATE || 200),
      timeUnit: '1s',
      duration: __ENV.DURATION || '30s',
      preAllocatedVUs: 50,
      maxVUs: 200,
    },
  },
  thresholds: {
    http_req_failed: ['rate<0.01'],
  },
};

export default function () {
  const response = http.get(`${BASE_URL}/actuator/health`);
  check(response, { 'status is 200': (r) => r.status === 200 });
}

export function handleSummary(data) {
  return {
    stdout: JSON.stringify({
      rps: data.metrics.http_reqs.values.rate,
      p50_ms: data.metrics.http_req_duration.values.med,
      p99_ms: data.metrics.http_req_duration.values['p(99)'],
      p999_ms: data.metrics.http_req_duration.values['p(99.9)'],
      error_rate: data.metrics.http_req_failed.values.rate,
      dropped_iterations: data.metrics.dropped_iterations ? data.metrics.dropped_iterations.values.count : 0,
    }, null, 2) + '\n',
    [`${__ENV.RUN_DIR || '.'}/summary.json`]: JSON.stringify(data, null, 2),
  };
}
