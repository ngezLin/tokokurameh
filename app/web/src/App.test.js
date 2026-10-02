import React from 'react';
import { render } from '@testing-library/react';

// Mock IntersectionObserver
window.IntersectionObserver = class {
  observe() {}
  unobserve() {}
  disconnect() {}
};

jest.mock('./components/store3d/CashierMini3D', () => {
  return function DummyCashier() {
    return <div data-testid="cashier-mini-3d">Simulasi Kasir 3D</div>;
  };
});

// Mock framer-motion
jest.mock('framer-motion', () => ({
  motion: {
    div: ({ children, className, ...props }) => <div className={className}>{children}</div>,
    h2: ({ children, className, ...props }) => <h2 className={className}>{children}</h2>,
    p: ({ children, className, ...props }) => <p className={className}>{children}</p>,
  },
}));

import TrustSection from './components/landing/TrustSection';

test('renders TrustSection with About Us and Cashier 3D', () => {
  const { getByText, getByTestId } = render(<TrustSection />);
  expect(getByText(/Tentang Klampis Depo/i)).toBeInTheDocument();
  expect(getByText(/Harga Jujur & Murah/i)).toBeInTheDocument();
  expect(getByTestId('cashier-mini-3d')).toBeInTheDocument();
});
