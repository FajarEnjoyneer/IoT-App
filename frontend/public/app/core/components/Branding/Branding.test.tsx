import { render, screen } from '@testing-library/react';
import React from 'react';
import { Branding } from './Branding';
import { ThemeProvider, createTheme } from '@grafana/ui';

describe('Branding component', () => {
    it('should have the correct AppTitle', () => {
        expect(Branding.AppTitle).toBe('Optimaxx');
    });

    it('should have the correct LoginTitle', () => {
        expect(Branding.LoginTitle).toBe('Welcome IIoT - Dashboard');
    });

    it('should render LoginLogo correctly', () => {
        const theme = createTheme();
        render(
            <ThemeProvider value={theme}>
                <Branding.LoginLogo />
            </ThemeProvider>
        );
        const img = screen.getByRole('img');
        expect(img).toBeInTheDocument();
        expect(img).toHaveAttribute('alt', 'Optimaxx');
    });

    it('should render MenuLogo correctly', () => {
        const theme = createTheme();
        render(
            <ThemeProvider value={theme}>
                <Branding.MenuLogo />
            </ThemeProvider>
        );
        const img = screen.getByRole('img');
        expect(img).toBeInTheDocument();
        expect(img).toHaveAttribute('alt', 'Optimaxx');
    });
});
