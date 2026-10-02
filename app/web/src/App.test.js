import React from 'react';
import { render } from '@testing-library/react';

// Mock framer-motion for Jest environment
jest.mock('framer-motion', () => ({
  motion: {
    div: ({ children, className, ...props }) => <div className={className}>{children}</div>,
  },
}));

import TrustSection from './components/landing/TrustSection';

test('renders TrustSection trust points correctly', () => {
  const { getByText } = render(<TrustSection />);
  expect(getByText(/Harga Jujur & Murah/i)).toBeInTheDocument();
  expect(getByText(/Pengiriman Hari Sama/i)).toBeInTheDocument();
  expect(getByText(/Toko Fisik Jelas/i)).toBeInTheDocument();
  expect(getByText(/Respon Cepat/i)).toBeInTheDocument();
});
