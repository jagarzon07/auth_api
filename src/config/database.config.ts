import { TypeOrmModuleOptions } from '@nestjs/typeorm';
import { User } from '../entities/user.entity';
import { envConfig } from './env.config';

export const databaseConfig: TypeOrmModuleOptions = {
  type: 'sqljs',
  location: envConfig.database.path,
  autoSave: true,
  entities: [User],
  synchronize: true,
  logging: envConfig.nodeEnv === 'development',
};
