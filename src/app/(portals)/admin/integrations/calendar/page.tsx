import type { Metadata } from "next";
import Subnav from "../subnav";
import CalendarClient from "./calendar-client";

export const metadata: Metadata = { title: "Social calendar — Admin" };
export const dynamic = "force-dynamic";

export default function CalendarPage() {
  return (
    <div>
      <div className="fabric-page-head">
        <h1>Calendar & queue</h1>
        <p>
          Every scheduled post, on the calendar and in the queue. Drag a post to another day to
          reschedule it; the publisher picks up due posts automatically.
        </p>
      </div>
      <Subnav />
      <CalendarClient />
    </div>
  );
}
