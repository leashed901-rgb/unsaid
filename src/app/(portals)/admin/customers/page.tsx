'use client';

import { useRouter } from 'next/navigation';
import { CustomersView } from '@/components/pawz/CustomersView';
import type { DawgNavSection } from '@/lib/types';

// Matches AAPAWZ: renders <CustomersView>.
// CustomersView self-fetches from /api/admin/crm/customers/directory.
export default function CustomersPage() {
  const router = useRouter();

  const navigate = (section: DawgNavSection) => {
    router.push(`/admin/${section === 'dashboard' ? 'dashboard' : section}`);
  };

  return (
    <CustomersView
      customers={[]}
      onAddCustomer={() => {}}
      onOpenNewAppointment={() => {}}
      onOpenAddPet={() => {}}
      onOpenTakePayment={() => {}}
      onOpenIntake={() => {}}
    />
  );
}
