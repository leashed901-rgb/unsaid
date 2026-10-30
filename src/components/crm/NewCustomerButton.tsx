"use client";

import { useState } from "react";
import { CustomerFormModal } from "@/components/crm/CustomerActions";

export default function NewCustomerButton() {
  const [open, setOpen] = useState(false);
  return (
    <>
      <button className="crm-btn" type="button" onClick={() => setOpen(true)}>New customer</button>
      {open && <CustomerFormModal onClose={() => setOpen(false)} />}
    </>
  );
}
