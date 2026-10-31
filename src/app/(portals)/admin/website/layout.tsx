import WebsiteShell from "@/components/admin/WebsiteShell";

/**
 * Website module frame: the fixed Website sidebar (Accounting
 * pattern, via WebsiteShell — the same treatment the Orders, CRM,
 * Support Desk and Ecommerce modules shipped with) wraps every
 * page under /admin/website: Website Settings, Website Analytics,
 * and CMS Management.
 */
export default function WebsiteLayout({ children }: { children: React.ReactNode }) {
  return <WebsiteShell>{children}</WebsiteShell>;
}
