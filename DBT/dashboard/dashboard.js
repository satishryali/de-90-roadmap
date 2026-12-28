"use strict";

const element = id => document.getElementById(id);
const startDate = element("start-date");
const endDate = element("end-date");
const refreshButton = element("refresh");
const resetButton = element("reset");
const badge = element("connection-badge");
const notice = element("notice");
const integer = new Intl.NumberFormat("en-US");
const dateLabel = new Intl.DateTimeFormat("en-US", { month: "short", day: "numeric", timeZone: "UTC" });
const timeLabel = new Intl.DateTimeFormat("en-US", { timeStyle: "short", timeZone: "UTC" });
const axisLabel = new Intl.NumberFormat("en-US", {
  style: "currency", currency: "USD", notation: "compact", maximumFractionDigits: 2,
});
let report = null;
let customDates = false;
let refreshError = "";

function money(cents) {
  const amount = cents < 0n ? -cents : cents;
  const sign = cents < 0n ? "−" : "";
  return `${sign}$${integer.format(amount / 100n)}.${String(amount % 100n).padStart(2, "0")}`;
}

function shortDate(isoDate) {
  return dateLabel.format(new Date(`${isoDate}T00:00:00Z`));
}

function addSvg(parent, tag, attributes, text) {
  const node = document.createElementNS("http://www.w3.org/2000/svg", tag);
  for (const [name, value] of Object.entries(attributes)) node.setAttribute(name, value);
  if (text !== undefined) node.textContent = text;
  parent.append(node);
  return node;
}

function drawChart(sales) {
  const chart = element("activity-chart");
  chart.replaceChildren();
  chart.toggleAttribute("hidden", sales.length === 0);
  element("chart-empty").hidden = sales.length > 0;
  element("chart-empty").textContent = "No payment activity in these dates.";
  if (!sales.length) return;

  const left = 70;
  const width = 632;
  const baseline = 195;
  const height = 167;
  const largest = sales.reduce((peak, row) => Math.max(peak, Number(row.gross), Number(row.refunds)), 100);
  const magnitude = 10 ** Math.floor(Math.log10(largest));
  const ceiling = Math.ceil(largest / magnitude) * magnitude;
  const step = width / sales.length;
  const barWidth = Math.min(39, step * 0.3);
  const labelEvery = Math.ceil(sales.length / 6);

  for (const fraction of [1, 0.5, 0]) {
    const y = baseline - height * fraction;
    addSvg(chart, "line", { x1: left, x2: left + width, y1: y, y2: y });
    addSvg(chart, "text", { x: left - 9, y: y + 4, "text-anchor": "end" },
      axisLabel.format(ceiling * fraction / 100));
  }

  sales.forEach((row, index) => {
    const middle = left + step * (index + 0.5);
    for (const [key, color, label, x] of [
      ["gross", "gross", "Payments", middle - barWidth - 2],
      ["refunds", "refund", "Refunds", middle + 2],
    ]) {
      const barHeight = height * Number(row[key]) / ceiling;
      if (barHeight === 0) continue;
      const bar = addSvg(chart, "rect", {
        x, y: baseline - barHeight, width: barWidth, height: barHeight,
        rx: Math.min(3, barWidth / 3), class: color,
      });
      addSvg(bar, "title", {}, `${row.date} · ${label}: ${money(BigInt(row[key]))}`);
    }
    if (index % labelEvery === 0) {
      addSvg(chart, "text", { x: middle, y: baseline + 22, "text-anchor": "middle" }, shortDate(row.date));
    }
  });
}

function showStatuses(orders, total) {
  const counts = new Map();
  for (const row of orders) counts.set(row.status, (counts.get(row.status) ?? 0) + row.count);

  const list = element("status-list");
  list.replaceChildren();
  const empty = element("orders-empty");
  empty.hidden = counts.size > 0;
  empty.textContent = "No orders placed in these dates.";

  const statuses = [...counts].sort((left, right) => right[1] - left[1] || left[0].localeCompare(right[0]));
  for (const [status, count] of statuses) {
    const row = document.createElement("li");
    row.className = "status-row";
    const line = document.createElement("div");
    line.className = "status-label";
    const label = document.createElement("span");
    label.className = "status-name";
    label.textContent = status;
    const value = document.createElement("span");
    value.className = "status-count";
    value.textContent = `${integer.format(count)} · ${Math.round(100 * count / total)}%`;
    const meter = document.createElement("progress");
    meter.className = "status-meter";
    meter.dataset.status = status;
    meter.max = total;
    meter.value = count;
    meter.setAttribute("aria-label", `${status} orders`);
    line.append(label, value);
    row.append(line, meter);
    list.append(row);
  }
}

function showLedger(sales) {
  const table = element("ledger-rows");
  table.replaceChildren();
  const label = element("ledger-count");
  label.textContent = `${sales.length} ${sales.length === 1 ? "activity date" : "activity dates"} in the selected range.`;
  if (!sales.length) {
    const cell = table.insertRow().insertCell();
    cell.colSpan = 5;
    cell.className = "empty";
    cell.textContent = "No payment or refund rows.";
    return;
  }

  for (const entry of sales) {
    const row = table.insertRow();
    const amounts = [entry.gross, entry.refunds, entry.net].map(value => money(BigInt(value)));
    [entry.date, ...amounts, integer.format(entry.events)].forEach(value => {
      row.insertCell().textContent = value;
    });
    row.cells[3].classList.add("net-cell");
    row.cells[3].classList.toggle("negative", BigInt(entry.net) < 0n);
  }
}

function drawReport() {
  const start = startDate.value;
  const end = endDate.value;
  const invalid = start && end && start > end;
  notice.textContent = refreshError || (invalid ? "The From date must be on or before the To date." : "");
  notice.hidden = !notice.textContent;
  if (!report) return;

  const inRange = row => !invalid && (!start || row.date >= start) && (!end || row.date <= end);
  const sales = report.sales.filter(inRange);
  const orders = report.orders.filter(inRange);
  const sum = key => sales.reduce((total, row) => total + BigInt(row[key]), 0n);
  const orderCount = orders.reduce((total, row) => total + row.count, 0);
  const net = sum("net");

  element("gross-total").textContent = invalid ? "—" : money(sum("gross"));
  element("refund-total").textContent = invalid ? "—" : money(sum("refunds"));
  element("net-total").textContent = invalid ? "—" : money(net);
  element("net-total").classList.toggle("negative", net < 0n);
  element("order-total").textContent = invalid ? "—" : integer.format(orderCount);
  drawChart(sales);
  showStatuses(orders, orderCount);
  showLedger(sales);
}

function useFullRange() {
  const dates = [...report.sales, ...report.orders].map(row => row.date).sort();
  startDate.value = dates[0] ?? "";
  endDate.value = dates.at(-1) ?? "";
  customDates = false;
}

async function refresh() {
  refreshButton.disabled = true;
  element("refresh-label").textContent = "Refreshing…";
  badge.dataset.state = "loading";
  badge.textContent = "Refreshing";
  refreshError = "";
  drawReport();

  try {
    const response = await fetch("/api/report", { cache: "no-store" });
    const data = await response.json();
    if (!response.ok) throw new Error(data.error || "The Snowflake refresh did not complete.");
    report = data;
    if (!customDates) useFullRange();
    for (const control of [startDate, endDate, resetButton]) control.disabled = false;
    badge.dataset.state = "ready";
    badge.textContent = "Snowflake connected";
    element("refresh-time").textContent = `Last refreshed ${timeLabel.format(new Date(data.refreshed_at))} UTC`;
    element("source-schema").textContent = `Source schema: ${data.schema}. Refresh this page after a dbt build to see changes.`;
  } catch (error) {
    badge.dataset.state = "error";
    badge.textContent = report ? "Refresh failed" : "Snowflake unavailable";
    refreshError = report ? `${error.message} Showing the last successful refresh.` : error.message;
    if (!report) {
      element("refresh-time").textContent = "No successful refresh yet";
      element("chart-empty").textContent = "Payment activity is unavailable.";
      element("orders-empty").textContent = "Order status is unavailable.";
    }
  } finally {
    refreshButton.disabled = false;
    element("refresh-label").textContent = "Refresh from Snowflake";
    drawReport();
  }
}

for (const input of [startDate, endDate]) {
  input.addEventListener("change", () => {
    customDates = true;
    drawReport();
  });
}
resetButton.addEventListener("click", () => {
  useFullRange();
  drawReport();
});
refreshButton.addEventListener("click", refresh);
refresh();
