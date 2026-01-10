module.exports = {
    verbose: true,
    testEnvironment: 'jsdom',
    testEnvironmentOptions: {
        customExportConditions: ['@grafana-app/source', 'browser'],
    },
    resolver: '<rootDir>/public/test/jest-resolver.js',
    moduleFileExtensions: ['ts', 'tsx', 'js', 'jsx', 'json'],
    moduleDirectories: ['node_modules', 'public'],
    testMatch: ['<rootDir>/public/app/**/*.test.{ts,tsx}'],
    setupFilesAfterEnv: ['<rootDir>/public/test/jest-setup.ts', '<rootDir>/public/test/setupTests.ts'],
    transform: {
        '^.+\\.(t|j)sx?$': [
            '@swc/jest',
            {
                sourceMaps: 'inline',
                jsc: {
                    parser: {
                        syntax: 'typescript',
                        tsx: true,
                        decorators: false,
                        dynamicImport: true,
                    },
                    transform: {
                        react: {
                            runtime: 'automatic',
                        },
                    },
                },
            },
        ],
    },
    moduleNameMapper: {
        '\\.(css|scss|sass)$': '<rootDir>/public/test/mocks/style.ts',
        '^react-inlinesvg$': '<rootDir>/public/test/mocks/react-inlinesvg.tsx',
        '\\.(s|p)?vg$': '<rootDir>/public/test/mocks/images.ts',
        '\\.(jpg|jpeg|png|gif|webp)$': '<rootDir>/public/test/mocks/images.ts',
        '^@locker/near-membrane-dom/custom-devtools-formatter$': '<rootDir>/node_modules/@locker/near-membrane-dom/dist/custom-devtools-formatter.cjs.js',
        '^img/(.*)$': '<rootDir>/public/img/$1',
        '^app/(.*)$': '<rootDir>/public/app/$1',
        '^test/(.*)$': '<rootDir>/public/test/$1',
        '^@grafana/data$': '<rootDir>/packages/grafana-data/src/index.ts',
        '^@grafana/ui$': '<rootDir>/packages/grafana-ui/src/index.ts',
        '^@grafana/runtime$': '<rootDir>/packages/grafana-runtime/src/index.ts',
        '^@grafana/i18n$': '<rootDir>/packages/grafana-i18n/src/index.ts',
        '^@grafana/schema/dist/esm/(.*)$': '<rootDir>/packages/grafana-schema/src/$1',
        '^@grafana/schema$': '<rootDir>/packages/grafana-schema/src/index.ts',
        '^@grafana/test-utils$': '<rootDir>/packages/grafana-test-utils/src/index.ts',
        '^@grafana/e2e-selectors$': '<rootDir>/packages/grafana-e2e-selectors/src/index.ts',
        '^@grafana/api-clients/rtkq/legacy/user$': '<rootDir>/packages/grafana-api-clients/src/clients/rtkq/user/index.ts',
        '^@grafana/api-clients/rtkq/(.*)$': '<rootDir>/packages/grafana-api-clients/src/clients/rtkq/$1',
        '^@grafana/api-clients$': '<rootDir>/packages/grafana-api-clients/src/index.ts',
    },
    transformIgnorePatterns: [
        'node_modules/(?!(grafana|@grafana|@leeoniya/ufuzzy|marked|d3|rxjs|ol|lodash-es|react-calendar|react-colorful|uuid|@glideapps/glide-data-grid|@wojtekmaj/date-utils|d3-color|d3-interpolate|d3-scale-chromatic|delaunator|get-user-locale|internmap|robust-predicates|leven|nanoid|memoize|mimic-function|monaco-promql|@kusto/monaco-kusto|monaco-editor|@msagl|vscode-languageserver-types|@bsull/augurs|react-data-grid|@grafana/llm|pkce-challenge))',
    ],
};
