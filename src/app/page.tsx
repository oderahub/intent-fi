'use client';

import { ConnectButton } from '@rainbow-me/rainbowkit';

export default function Home() {
  return (
    <main className="min-h-screen bg-gradient-to-br from-gray-900 via-purple-900 to-gray-900 flex flex-col items-center justify-center p-8">
      <div className="max-w-4xl w-full space-y-8">
        <div className="text-center space-y-4">
          <h1 className="text-6xl font-bold text-white">
            Intent.fi
          </h1>
          <p className="text-2xl text-gray-300">
            AI-Powered RWA + DeFi Yield Optimizer
          </p>
          <p className="text-xl text-purple-300">
            Tell us what you want. Our AI does the rest.
          </p>
        </div>

        <div className="flex justify-center">
          <ConnectButton />
        </div>

        <div className="grid md:grid-cols-3 gap-6 mt-12">
          <div className="bg-white/10 backdrop-blur-sm rounded-lg p-6 border border-purple-500/20">
            <h3 className="text-xl font-semibold text-white mb-2">RWA-First</h3>
            <p className="text-gray-300">
              Prioritizes institutional-grade assets over pure DeFi
            </p>
          </div>
          <div className="bg-white/10 backdrop-blur-sm rounded-lg p-6 border border-purple-500/20">
            <h3 className="text-xl font-semibold text-white mb-2">Intent-Based</h3>
            <p className="text-gray-300">
              Natural language input vs complex dashboards
            </p>
          </div>
          <div className="bg-white/10 backdrop-blur-sm rounded-lg p-6 border border-purple-500/20">
            <h3 className="text-xl font-semibold text-white mb-2">Compliance-Ready</h3>
            <p className="text-gray-300">
              KYC gates, sanctions screening, audit trails
            </p>
          </div>
        </div>

        <div className="text-center text-gray-400 text-sm mt-8">
          <p>Built for Mantle Global Hackathon 2025</p>
        </div>
      </div>
    </main>
  );
}
