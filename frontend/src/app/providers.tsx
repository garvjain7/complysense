import React from 'react';

interface ProvidersProps {
  children: React.ReactNode;
}

export default function Providers({ children }: ProvidersProps) {
  // Global providers like React Query Client or custom Context can go here.
  return <>{children}</>;
}
