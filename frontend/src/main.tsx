import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';
import './index.css';

declare const __ARGUS_BUILD_NUMBER__: string;

const buildMeta = document.querySelector<HTMLMetaElement>('meta[name="argus-build-number"]');
const previousBuild = localStorage.getItem('argus-build-number');
if (previousBuild !== __ARGUS_BUILD_NUMBER__) {
  buildMeta?.setAttribute('content', __ARGUS_BUILD_NUMBER__);
  localStorage.setItem('argus-build-number', __ARGUS_BUILD_NUMBER__);
  if (
    previousBuild !== null &&
    sessionStorage.getItem('argus-build-reload') !== __ARGUS_BUILD_NUMBER__
  ) {
    sessionStorage.setItem('argus-build-reload', __ARGUS_BUILD_NUMBER__);
    window.location.reload();
  }
}

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);
