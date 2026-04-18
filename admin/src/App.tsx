import { useEffect, useState } from "react";
import type { FormEvent } from "react";
import axios from "axios";
import {
  Bar,
  BarChart,
  CartesianGrid,
  Legend,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import "./App.css";

type Role = "admin" | "sales" | "delivery";

type UserRecord = {
  id: number;
  name: string;
  email: string;
  role: Role;
};

type OrderRecord = {
  id: number;
  latitude: number;
  longitude: number;
  amount: number;
  image_url: string;
  status: "pending" | "assigned" | "delivered";
  created_at: string;
  creator: Pick<UserRecord, "id" | "name" | "email">;
  assignee: Pick<UserRecord, "id" | "name" | "email"> | null;
};

type AnalyticsResponse = {
  total_orders: number;
  total_revenue: number;
  orders_by_status: Array<{ status: string; total: number }>;
  sales_performance: Array<{
    id: number;
    name: string;
    total_orders: number;
    total_revenue: number;
  }>;
  delivery_performance: Array<{
    id: number;
    name: string;
    assigned_orders: number;
    delivered_orders: number;
  }>;
  daily_trend: Array<{ label: string; orders: number; revenue: number }>;
};

type OrdersResponse = {
  data: OrderRecord[];
};

type UsersResponse = {
  data: UserRecord[];
};

const mockAnalytics: AnalyticsResponse = {
  total_orders: 248,
  total_revenue: 74290,
  orders_by_status: [
    { status: "pending", total: 41 },
    { status: "assigned", total: 87 },
    { status: "delivered", total: 120 },
  ],
  sales_performance: [
    { id: 1, name: "Sara Khan", total_orders: 74, total_revenue: 24120 },
    { id: 2, name: "Nadim Rahman", total_orders: 58, total_revenue: 18680 },
    { id: 3, name: "Maliha Noor", total_orders: 46, total_revenue: 14310 },
  ],
  delivery_performance: [
    { id: 4, name: "Imran Ali", assigned_orders: 55, delivered_orders: 49 },
    { id: 5, name: "Tasnia Jahan", assigned_orders: 44, delivered_orders: 39 },
    { id: 6, name: "Rafi Islam", assigned_orders: 38, delivered_orders: 32 },
  ],
  daily_trend: [
    { label: "Apr 05", orders: 12, revenue: 3410 },
    { label: "Apr 06", orders: 18, revenue: 5020 },
    { label: "Apr 07", orders: 15, revenue: 4710 },
    { label: "Apr 08", orders: 19, revenue: 5980 },
    { label: "Apr 09", orders: 14, revenue: 4220 },
    { label: "Apr 10", orders: 21, revenue: 6460 },
    { label: "Apr 11", orders: 17, revenue: 5130 },
  ],
};

const mockOrders: OrderRecord[] = [
  {
    id: 1001,
    latitude: 23.8103,
    longitude: 90.4125,
    amount: 540,
    image_url:
      "https://images.unsplash.com/photo-1519003722824-194d4455a60c?auto=format&fit=crop&w=900&q=80",
    status: "pending",
    created_at: "2026-04-18T08:10:00Z",
    creator: { id: 2, name: "Sara Khan", email: "sara@delivera.app" },
    assignee: null,
  },
  {
    id: 1002,
    latitude: 23.7465,
    longitude: 90.376,
    amount: 1180,
    image_url:
      "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=900&q=80",
    status: "assigned",
    created_at: "2026-04-18T10:30:00Z",
    creator: { id: 3, name: "Nadim Rahman", email: "nadim@delivera.app" },
    assignee: { id: 4, name: "Imran Ali", email: "imran@delivera.app" },
  },
  {
    id: 1003,
    latitude: 23.7806,
    longitude: 90.2792,
    amount: 920,
    image_url:
      "https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=900&q=80",
    status: "delivered",
    created_at: "2026-04-17T16:45:00Z",
    creator: { id: 1, name: "Maliha Noor", email: "maliha@delivera.app" },
    assignee: { id: 5, name: "Tasnia Jahan", email: "tasnia@delivera.app" },
  },
];

const mockUsers: UserRecord[] = [
  { id: 1, name: "Admin User", email: "admin@delivera.app", role: "admin" },
  { id: 2, name: "Sara Khan", email: "sara@delivera.app", role: "sales" },
  { id: 3, name: "Nadim Rahman", email: "nadim@delivera.app", role: "sales" },
  { id: 4, name: "Imran Ali", email: "imran@delivera.app", role: "delivery" },
  {
    id: 5,
    name: "Tasnia Jahan",
    email: "tasnia@delivera.app",
    role: "delivery",
  },
];

const api = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL ?? "http://localhost:8000/api/v1",
  timeout: 10000,
});

function App() {
  const [email, setEmail] = useState("admin@delivera.app");
  const [password, setPassword] = useState("password");
  const [token, setToken] = useState<string | null>(null);
  const [analytics, setAnalytics] = useState<AnalyticsResponse>(mockAnalytics);
  const [orders, setOrders] = useState<OrderRecord[]>(mockOrders);
  const [users, setUsers] = useState<UserRecord[]>(mockUsers);
  const [status, setStatus] = useState(
    "Using mock data. Connect the Laravel API to replace this view.",
  );
  const [selectedOrderId, setSelectedOrderId] = useState<number>(
    mockOrders[0].id,
  );

  const selectedOrder =
    orders.find((order) => order.id === selectedOrderId) ?? orders[0];

  useEffect(() => {
    if (!token) {
      return;
    }

    const headers = { Authorization: `Bearer ${token}` };

    Promise.all([
      api.get<AnalyticsResponse>("/analytics", { headers }),
      api.get<OrdersResponse>("/orders", { headers }),
      api.get<UsersResponse>("/users", { headers }),
    ])
      .then(([analyticsResponse, ordersResponse, usersResponse]) => {
        setAnalytics(analyticsResponse.data);
        setOrders(ordersResponse.data.data);
        setUsers(usersResponse.data.data);
        setSelectedOrderId(ordersResponse.data.data[0]?.id ?? mockOrders[0].id);
        setStatus("Connected to live API data.");
      })
      .catch(() => {
        setStatus(
          "Live API unavailable. Showing mock operational data instead.",
        );
      });
  }, [token]);

  function handleLogin(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    api
      .post("/auth/login", { email, password })
      .then((response) => {
        setToken(response.data.token as string);
        setStatus("Authenticated against the API.");
      })
      .catch(() => {
        setToken("mock-admin-token");
        setStatus(
          "API login unavailable. Using mock admin session for layout preview.",
        );
      });
  }

  const revenueTarget = 90000;
  const attainment = Math.round(
    (analytics.total_revenue / revenueTarget) * 100,
  );

  return (
    <div className="app-shell">
      <aside className="side-panel">
        <p className="eyebrow">Delivera Control</p>
        <h1>Admin operations for orders, revenue, and field delivery.</h1>
        <p className="lede">
          JWT-based admin access, analytics monitoring, user oversight, and live
          location review from a single panel.
        </p>

        <form className="login-card" onSubmit={handleLogin}>
          <label>
            <span>Email</span>
            <input
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              type="email"
            />
          </label>
          <label>
            <span>Password</span>
            <input
              value={password}
              onChange={(event) => setPassword(event.target.value)}
              type="password"
            />
          </label>
          <button type="submit">Enter Admin Panel</button>
        </form>

        <div className="status-card">
          <strong>Session</strong>
          <p>{status}</p>
        </div>
      </aside>

      <main className="dashboard">
        <section className="hero-band">
          <div>
            <p className="eyebrow">Today</p>
            <h2>Operational overview</h2>
          </div>
          <div className="attainment-ring">
            <span>{attainment}%</span>
            <small>revenue target</small>
          </div>
        </section>

        <section className="metric-grid">
          <article>
            <span>Total orders</span>
            <strong>{analytics.total_orders}</strong>
          </article>
          <article>
            <span>Total revenue</span>
            <strong>${analytics.total_revenue.toLocaleString()}</strong>
          </article>
          <article>
            <span>Assigned orders</span>
            <strong>
              {analytics.orders_by_status.find(
                (item) => item.status === "assigned",
              )?.total ?? 0}
            </strong>
          </article>
          <article>
            <span>Delivered orders</span>
            <strong>
              {analytics.orders_by_status.find(
                (item) => item.status === "delivered",
              )?.total ?? 0}
            </strong>
          </article>
        </section>

        <section className="chart-grid">
          <article className="panel">
            <header>
              <h3>Orders and revenue trend</h3>
            </header>
            <ResponsiveContainer width="100%" height={260}>
              <LineChart data={analytics.daily_trend}>
                <CartesianGrid strokeDasharray="4 4" stroke="#d8d1c5" />
                <XAxis dataKey="label" stroke="#6d6559" />
                <YAxis stroke="#6d6559" />
                <Tooltip />
                <Legend />
                <Line
                  type="monotone"
                  dataKey="orders"
                  stroke="#116466"
                  strokeWidth={3}
                  dot={false}
                />
                <Line
                  type="monotone"
                  dataKey="revenue"
                  stroke="#d97d54"
                  strokeWidth={3}
                  dot={false}
                />
              </LineChart>
            </ResponsiveContainer>
          </article>

          <article className="panel">
            <header>
              <h3>Orders by status</h3>
            </header>
            <ResponsiveContainer width="100%" height={260}>
              <BarChart data={analytics.orders_by_status}>
                <CartesianGrid strokeDasharray="4 4" stroke="#d8d1c5" />
                <XAxis dataKey="status" stroke="#6d6559" />
                <YAxis stroke="#6d6559" />
                <Tooltip />
                <Bar dataKey="total" fill="#2d4f5c" radius={[10, 10, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </article>
        </section>

        <section className="content-grid">
          <article className="panel wide-panel">
            <header>
              <h3>Orders table</h3>
            </header>
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>ID</th>
                    <th>Sales</th>
                    <th>Assigned to</th>
                    <th>Status</th>
                    <th>Amount</th>
                    <th>Created</th>
                  </tr>
                </thead>
                <tbody>
                  {orders.map((order) => (
                    <tr
                      key={order.id}
                      onClick={() => setSelectedOrderId(order.id)}
                    >
                      <td>#{order.id}</td>
                      <td>{order.creator.name}</td>
                      <td>{order.assignee?.name ?? "Unassigned"}</td>
                      <td>
                        <span className={`status status-${order.status}`}>
                          {order.status}
                        </span>
                      </td>
                      <td>${order.amount}</td>
                      <td>{new Date(order.created_at).toLocaleDateString()}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </article>

          <article className="panel map-panel">
            <header>
              <h3>Location preview</h3>
            </header>
            <iframe
              title="Selected order location"
              src={`https://www.google.com/maps?q=${selectedOrder.latitude},${selectedOrder.longitude}&output=embed`}
              loading="lazy"
            />
            <p className="map-caption">
              Order #{selectedOrder.id} at {selectedOrder.latitude},{" "}
              {selectedOrder.longitude}
            </p>
          </article>
        </section>

        <section className="content-grid secondary-grid">
          <article className="panel">
            <header>
              <h3>Sales performance</h3>
            </header>
            <ul className="rank-list">
              {analytics.sales_performance.map((entry) => (
                <li key={entry.id}>
                  <div>
                    <strong>{entry.name}</strong>
                    <span>{entry.total_orders} orders</span>
                  </div>
                  <b>${entry.total_revenue}</b>
                </li>
              ))}
            </ul>
          </article>

          <article className="panel">
            <header>
              <h3>Delivery performance</h3>
            </header>
            <ul className="rank-list">
              {analytics.delivery_performance.map((entry) => (
                <li key={entry.id}>
                  <div>
                    <strong>{entry.name}</strong>
                    <span>
                      {entry.delivered_orders}/{entry.assigned_orders} delivered
                    </span>
                  </div>
                  <b>
                    {Math.round(
                      (entry.delivered_orders /
                        Math.max(entry.assigned_orders, 1)) *
                        100,
                    )}
                    %
                  </b>
                </li>
              ))}
            </ul>
          </article>

          <article className="panel">
            <header>
              <h3>User management</h3>
            </header>
            <ul className="user-list">
              {users.map((user) => (
                <li key={user.id}>
                  <div>
                    <strong>{user.name}</strong>
                    <span>{user.email}</span>
                  </div>
                  <small>{user.role}</small>
                </li>
              ))}
            </ul>
          </article>
        </section>
      </main>
    </div>
  );
}

export default App;
