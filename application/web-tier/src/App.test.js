import { render, screen } from '@testing-library/react';
import App from './App';

test('renders the CloudShop application homepage', () => {
  render(<App />);

  expect(
    screen.getByRole('heading', {
      name: /AWS 3-TIER WEB APP DEMO/i
    })
  ).toBeInTheDocument();

  expect(
    screen.getByRole('img', {
      name: /3T Web App Architecture/i
    })
  ).toBeInTheDocument();

  expect(
    screen.getByRole('button', {
      name: /Toggle menu/i
    })
  ).toBeInTheDocument();
});
