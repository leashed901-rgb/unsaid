import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "UnSaid — Make the feeling tangible",
  description: "Meaningful gifts, considered essentials, and everyday ways to say what matters.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}