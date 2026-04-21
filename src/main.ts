import 'dotenv/config';
import { NestFactory } from '@nestjs/core';
import { ValidationPipe } from '@nestjs/common';
import { AppModule } from './app.module';
import * as cookieParser from 'cookie-parser';
import { envConfig, validateEnvConfig } from './config/env.config';

async function bootstrap() {
  validateEnvConfig();

  const app = await NestFactory.create(AppModule);

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );

  app.use(cookieParser());

  app.enableCors({
    origin: envConfig.cors.origin,
    credentials: true,
  });

  await app.listen(envConfig.port);

  console.log(`🚀 Application is running on: http://localhost:${envConfig.port}`);
  console.log(`📝 Default user created: username=admin, password=123456`);
}

bootstrap();
