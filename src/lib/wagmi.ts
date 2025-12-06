import { getDefaultConfig } from '@rainbow-me/rainbowkit';
import { mantleSepolia, mantle } from './chains';

export const config = getDefaultConfig({
  appName: 'Intent.fi',
  projectId: process.env.NEXT_PUBLIC_WALLETCONNECT_ID || 'YOUR_PROJECT_ID',
  chains: [mantleSepolia, mantle],
  ssr: true,
});
