"use client";

import type { ReactNode } from "react";
import AppNavbar from "@/components/AppNavbar";
import TicketNotificationBell from "@/components/TicketNotificationBell";

// The one header used by every D3 page: the combined app's navbar with the
// HRMS breadcrumb. The ticket page passes its own bell, fed by the tickets it
// already loaded; every other page uses the standalone ticket bell.
export default function AppHeader({ pageTitle, notificationSlot }: { pageTitle: ReactNode; notificationSlot?: ReactNode }) {
  return <AppNavbar breadcrumbs={["HRMS", pageTitle]} bell={notificationSlot ?? <TicketNotificationBell />} />;
}
